/* global console */
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const PATTERNS = [
  {
    name: "classic_or_oauth_prefix",
    grep: "gh[pousr]_[A-Za-z0-9]{36}",
    regex: /gh[pousr]_[A-Za-z0-9]{36}/g
  },
  {
    name: "fine_grained_prefix",
    grep: "github_pat_[A-Za-z0-9_]{80,}",
    regex: /github_pat_[A-Za-z0-9_]{80,}/g
  }
];

function git(args, options = {}) {
  return execFileSync("git", args, {
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
    stdio: ["ignore", "pipe", "pipe"],
    ...options
  });
}

function maybeGit(args) {
  try {
    return { status: 0, stdout: git(args) };
  } catch (error) {
    return {
      status: error.status ?? 1,
      stdout: error.stdout?.toString() ?? ""
    };
  }
}

function splitLines(value) {
  return value.trim().split(/\r?\n/).filter(Boolean);
}

function trackedFiles() {
  return git(["ls-files", "-z"])
    .split("\0")
    .filter(Boolean)
    .filter((file) => file !== ".env");
}

function selectedRefs() {
  const refs = new Set(["HEAD"]);
  for (const namespace of ["refs/heads", "refs/remotes/origin", "refs/tags"]) {
    for (const ref of splitLines(
      git(["for-each-ref", "--format=%(refname)", namespace])
    )) {
      refs.add(ref);
    }
  }
  return [...refs];
}

function scanTextByLines(text, regex) {
  const lines = [];
  let hitCount = 0;

  text.split(/\r?\n/).forEach((line, index) => {
    const matches = line.match(regex);
    if (matches) {
      hitCount += matches.length;
      lines.push(index + 1);
    }
  });

  return { hitCount, lines };
}

function scanWorktree(files) {
  const summary = [];

  for (const pattern of PATTERNS) {
    let totalHits = 0;
    const hits = [];

    for (const file of files) {
      let text;
      try {
        text = readFileSync(file, "utf8");
      } catch {
        continue;
      }

      const result = scanTextByLines(text, pattern.regex);
      if (result.hitCount > 0) {
        totalHits += result.hitCount;
        hits.push({ file, lines: result.lines, hitCount: result.hitCount });
      }
    }

    summary.push({ patternType: pattern.name, totalHits, files: hits });
  }

  return summary;
}

function scanHistory(commits) {
  const summary = [];

  for (const pattern of PATTERNS) {
    let totalHits = 0;
    let commitsWithHits = 0;
    const byFile = new Map();

    for (const commit of commits) {
      const grep = maybeGit(["grep", "-I", "-l", "-E", pattern.grep, commit]);
      if (grep.status === 1) {
        continue;
      }
      if (grep.status !== 0) {
        throw new Error(`git grep failed for ${commit}`);
      }

      const files = splitLines(grep.stdout).map((entry) =>
        entry.replace(/^.*?:/, "")
      );
      if (files.length > 0) {
        commitsWithHits += 1;
      }

      for (const file of files) {
        let text;
        try {
          text = git(["show", `${commit}:${file}`]);
        } catch {
          continue;
        }

        const result = scanTextByLines(text, pattern.regex);
        if (result.hitCount === 0) {
          continue;
        }

        let record = byFile.get(file);
        if (!record) {
          record = { file, lines: new Set(), commitCount: 0, hitCount: 0 };
          byFile.set(file, record);
        }

        record.commitCount += 1;
        record.hitCount += result.hitCount;
        totalHits += result.hitCount;
        for (const line of result.lines) {
          record.lines.add(line);
        }
      }
    }

    summary.push({
      patternType: pattern.name,
      commitsWithHits,
      totalHits,
      files: [...byFile.values()]
        .map((record) => ({
          file: record.file,
          lines: [...record.lines].sort((a, b) => a - b),
          commitCount: record.commitCount,
          hitCount: record.hitCount
        }))
        .sort((left, right) => right.hitCount - left.hitCount)
    });
  }

  return summary;
}

function sumHits(summary) {
  return summary.reduce((total, entry) => total + entry.totalHits, 0);
}

const files = trackedFiles();
const refs = selectedRefs();
const commits = [...new Set(splitLines(git(["rev-list", ...refs])))];
const worktreeSummary = scanWorktree(files);
const historySummary = scanHistory(commits);
const envIgnored =
  maybeGit(["check-ignore", "-q", ".env"]).status === 0 ? "yes" : "no";
const envTracked = git(["ls-files", "--", ".env"]).trim() ? "yes" : "no";

console.log(
  JSON.stringify(
    {
      scanner: "github-token-patterns-sanitized",
      note: "Reports counts, files, and line numbers only. It never prints matched values.",
      refsScanned: refs.length,
      commitsScanned: commits.length,
      worktreeFilesScanned: files.length,
      envIgnored,
      envTracked,
      worktreeSecretHits: sumHits(worktreeSummary),
      historySecretHits: sumHits(historySummary),
      worktreeSummary,
      historySummary
    },
    null,
    2
  )
);
