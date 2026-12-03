---
name: github-linkedin-publish
description: Use when a finished project must go public - push it to GitHub and post it on LinkedIn. Triggers on "publish", "up ke github", "post linkedin", "project baru selesai".
---
# Publish a project: GitHub then LinkedIn

## 1. GitHub first (the post needs the repo URL)

```bash
DESC="one-line description" bash ~/.omp/agent/skills/github-linkedin-publish/publish.sh /path/to/project
```

Init/add/commit if needed, create the public repo if missing, push, print the URL.
Token: the `github.com` line in `~/.git-credentials` (user `coxess`).

## 2. LinkedIn post

Write the post from real material only (README, commits) - 4 short paragraphs max, ID by default, repo link at the end, 4-6 hashtags. Show the text in chat before posting.

```js
const { liPost } = await import(`${process.env.HOME}/.omp/agent/skills/github-linkedin-publish/linkedin-post.js`);
await liPost("<post text>");                     // drafts: opens composer, types, screenshot for review
await liPost("<post text>", { publish: true }); // asks the user in chat, then clicks Post
```

Needs the Chrome relay (`browser.relay`) reachable from this machine. If it is not, hand the text to the user for manual paste instead. Pass `app: "auto"` to test against `test/li-mock.html` with a throwaway browser.

## Rules

- Never invent facts in the post: only what the repo shows.
- `publish: true` only after the user has seen the text.
