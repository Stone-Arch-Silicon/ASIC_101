// Regression for the actual renderer used by the course (no DOM/network needed).
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const root = path.resolve(__dirname, "../..");
const app = fs.readFileSync(path.join(root, "app.js"), "utf8");
const begin = app.indexOf("/*__MD_START__*/");
const end = app.indexOf("/*__MD_END__*/");
assert.ok(begin >= 0 && end > begin, "Renderer boundaries are required");
const renderer = vm.createContext({});
vm.runInContext(app.slice(begin, end), renderer);
const split = row => Array.from(renderer.splitRow(row));
assert.deepEqual(split("| Operation | Meaning |"), ["Operation", "Meaning"]);
assert.deepEqual(split("| `a | b` | OR |"), ["`a | b`", "OR"]);
assert.deepEqual(split("| `a || b` | logical OR |"), ["`a || b`", "logical OR"]);
assert.deepEqual(split("| `a \\| b` | OR |"), ["`a | b`", "OR"]);
assert.deepEqual(split("| a \\| b | escaped |"), ["a | b", "escaped"]);
assert.deepEqual(split("| a \\\\| b |"), ["a \\\\", "b"]);
assert.deepEqual(split("| a | | c |"), ["a", "", "c"]);
assert.deepEqual(split("a | b"), ["a", "b"]);
assert.deepEqual(split("| ``a ` | b`` | c |"), ["``a ` | b``", "c"]);

const table = renderer.mdToHtml("| Expression | Meaning |\n|---|---|\n| `a | b` | OR |\n| `a || b` | logical OR |");
assert.match(table, /<td><code>a \| b<\/code><\/td><td>OR<\/td>/);
assert.match(table, /<td><code>a \|\| b<\/code><\/td><td>logical OR<\/td>/);
assert.equal((table.match(/<td>/g) || []).length, 4);
assert.equal(renderer.inline("<script>alert(1)</script>"),
  "&lt;script&gt;alert(1)&lt;/script&gt;");
assert.equal(renderer.inline("`a < b && c`"), "<code>a &lt; b &amp;&amp; c</code>");
renderer.setMdBase("Pages/");
assert.match(renderer.inline("[next](page_9.md)"), /href="#page_9"/);
assert.match(renderer.inline("![layout](img/test.png)"), /src="Pages\/img\/test.png"/);
renderer.resetSlugs();
assert.equal(renderer.slug("Repeated heading"), "repeated-heading");
assert.equal(renderer.slug("Repeated heading"), "repeated-heading-1");

for (let n = 1; n <= 25; n++) {
  const source = fs.readFileSync(path.join(root, "Pages", "page_" + n + ".md"), "utf8");
  renderer.resetSlugs();
  const html = renderer.mdToHtml(source);
  assert.match(html, /<h1 /, "Lesson " + n + " lost its heading");
  assert.ok(!html.includes("<script"), "Raw script HTML must be escaped");
  // Every rendered table row must retain the header's column count.
  for (const match of html.matchAll(/<table>([\s\S]*?)<\/table>/g)) {
    const headerCount = (match[1].match(/<th[ >]/g) || []).length;
    assert.ok(headerCount > 0);
    for (const row of match[1].matchAll(/<tbody>([\s\S]*?)<\/tbody>/g)) {
      for (const cells of row[1].matchAll(/<tr>([\s\S]*?)<\/tr>/g)) {
        assert.equal((cells[1].match(/<td[ >]/g) || []).length, headerCount, "Lesson " + n);
      }
    }
  }
}
console.log("PASS: renderer regressions and all 25 lessons");
