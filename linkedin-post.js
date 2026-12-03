// LinkedIn post composer via the omp Chrome relay.
// Run inside an omp eval cell:
//   const { liPost } = await import("<path>/linkedin-post.js");
//   await liPost("text")                    // fill the composer, leave it open for review
//   await liPost("text", { publish: true }) // fill, ask the user, then click Post
export async function liPost(text, { publish = false, url = "https://www.linkedin.com/feed/", app } = {}) {
  if (text.length > 3000) throw new Error(`post is ${text.length} chars; LinkedIn's limit is 3000`);
  const tab = await browser.open({ name: "linkedin-post", url, timeout: 90, app });
  const dlg = 'div[role="dialog"]';
  const editor = `${dlg} div[contenteditable="true"]`;

  await tab.waitForSelector("text/Start a post", { timeout: 60000 });
  await tab.click("text/Start a post");
  await tab.waitForSelector(editor, { timeout: 30000 });
  await tab.type(editor, text);
  const shot = await tab.screenshot({ selector: dlg }).catch(() => null);

  if (!publish) return { drafted: true, chars: text.length, shot };

  const answer = await tool.ask({
    i: "Confirming LinkedIn post",
    html: `<form><p>Post this to LinkedIn now?</p><pre>${text.replace(/&/g, "&amp;").replace(/</g, "&lt;")}</pre>
<label><input type="checkbox" name="post" value="yes" checked> Post it</label></form>`,
  });
  if (!answer?.post) return { drafted: true, posted: false, reason: "user did not confirm" };

  await tab.click('role/button[name="Post"]');
  // resolved value is false when the dialog is gone; a timeout throws while it stays open
  const stillOpen = await tab.waitForSelector(dlg, { hidden: true, timeout: 20000 }).catch(() => true);
  if (stillOpen === false) return { posted: true };
  return { posted: false, reason: "composer stayed open - check the screenshot", shot: await tab.screenshot({ selector: dlg }).catch(() => null) };
}
