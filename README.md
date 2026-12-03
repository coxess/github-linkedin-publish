# github-linkedin-publish

Two scripts that close the loop on a finished project: push it to GitHub, then post it on LinkedIn.

| File | What |
|---|---|
| `publish.sh` | commit + create the GitHub repo if missing + push (via the token in `~/.git-credentials`) |
| `linkedin-post.js` | fill the LinkedIn composer through the omp Chrome relay; publish only after you confirm |
| `SKILL.md` | agent skill: triggers the flow at the end of a project |

## Use

```bash
DESC="what it is" bash publish.sh /path/to/project     # → https://github.com/<you>/<project>
```

```js
// in an omp eval cell
const { liPost } = await import("/path/to/linkedin-post.js");
await liPost("post text");                     // draft + screenshot
await liPost("post text", { publish: true }); // confirm, then post
```

Install as a skill (any machine with omp):

```bash
git clone https://github.com/coxess/github-linkedin-publish.git ~/.omp/agent/skills/github-linkedin-publish
```

## Self-test

The composer flow has a mock page (`test/li-mock.html`, React-style delegated handlers) so selector changes can be checked without touching LinkedIn:

```bash
python3 -m http.server 8901 --directory test &
```

```js
const { liPost } = await import("/path/to/linkedin-post.js");
await liPost("draft",  { url: "http://127.0.0.1:8901/li-mock.html", app: "auto" }); // → {drafted:true}
// publish: stub tool.ask → {"post":"yes"} → {posted:true}; → {} → {posted:false, reason:"user did not confirm"}
```

Not automated by choice: the LinkedIn draft itself. The post text is written per project (from the README) and shown to you before it goes out.
