"""Render Toolwisz repo files as a GitHub-style HTML preview."""
import markdown
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FILES = ["README.md", "CONTRIBUTING.md", "SECURITY.md", "LICENSE"]

# GitHub-like file list from tracked files
tracked = subprocess.run(["git", "ls-files"], capture_output=True, text=True,
                         cwd=ROOT).stdout.split()

def build_tree(files):
    tree = {}
    for f in sorted(files):
        parts = f.split("/")
        node = tree
        for p in parts[:-1]:
            node = node.setdefault(p + "/", {})
        node[parts[-1]] = None
    return tree

def tree_html(node, depth=0):
    out = []
    dirs = sorted([k for k in node if k.endswith("/")])
    files = sorted([k for k in node if not k.endswith("/")])
    for d in dirs:
        out.append('<div class="row" style="padding-left:%dpx"><span class="ic">\U0001F4C1</span> %s</div>' % (depth * 16, d[:-1]))
        out.append(tree_html(node[d], depth + 1))
    for f in files:
        out.append('<div class="row" style="padding-left:%dpx"><span class="ic">\U0001F4C4</span> %s</div>' % (depth * 16, f))
    return "".join(out)

CSS = """
:root {
  --bg: #ffffff; --fg: #1F2328; --border: #d0d7de; --border-soft: #d8dee4;
  --code-bg: #f0f1f2; --pre-bg: #f6f8fa; --nav-bg: #f6f8fa; --stripe: #f6f8fa;
  --link: #0969da; --muted: #59636e; --quote: #d0d7de;
}
html[data-theme="dark"] {
  --bg: #0d1117; --fg: #e6edf3; --border: #30363d; --border-soft: #30363d;
  --code-bg: #262c36; --pre-bg: #151b23; --nav-bg: #010409; --stripe: #161b22;
  --link: #58a6ff; --muted: #8b949e; --quote: #30363d;
}
body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Noto Sans', Helvetica, Arial, sans-serif;
       color: var(--fg); background: var(--bg); margin: 0; }
.wrap { max-width: 1012px; margin: 0 auto; padding: 24px 32px 80px; }
nav { position: sticky; top: 0; background: var(--nav-bg); border-bottom: 1px solid var(--border);
       padding: 10px 32px; font-size: 14px; z-index: 10; }
nav a { color: var(--link); text-decoration: none; margin-right: 18px; font-weight: 600; }
h1, h2 { border-bottom: 1px solid var(--border-soft); padding-bottom: .3em; font-weight: 600; }
h1 { font-size: 2em; } h2 { font-size: 1.5em; } h3 { font-size: 1.25em; font-weight: 600; }
a { color: var(--link); text-decoration: none; } a:hover { text-decoration: underline; }
code { background: var(--code-bg); padding: .2em .4em; border-radius: 6px; font-size: 85%;
       font-family: ui-monospace, SFMono-Regular, 'SF Mono', Menlo, Consolas, monospace; }
pre { background: var(--pre-bg); padding: 16px; border-radius: 6px; overflow: auto; font-size: 85%; }
pre code { background: none; padding: 0; }
table { border-collapse: collapse; margin: 16px 0; display: block; overflow: auto; }
table th, table td { border: 1px solid var(--border); padding: 6px 13px; }
table tr:nth-child(2n) { background: var(--stripe); }
blockquote { border-left: 4px solid var(--quote); margin: 0 0 16px; padding: 0 16px; color: var(--muted); }
img { max-width: 100%; }
hr { border: 0; border-top: 2px solid var(--border-soft); height: 1px; }
.filebox { border: 1px solid var(--border); border-radius: 6px; margin: 24px 0; }
.filehead { background: var(--nav-bg); border-bottom: 1px solid var(--border); padding: 8px 16px;
            font-weight: 600; font-size: 14px; border-radius: 6px 6px 0 0; }
.filebody { padding: 24px 32px; }
.row { padding: 6px 0; font-size: 14px; border-bottom: 1px solid var(--stripe); }
.ic { margin-right: 6px; }
.meta { color: var(--muted); font-size: 13px; }
#themeToggle { position: fixed; top: 8px; right: 16px; z-index: 20; cursor: pointer;
  background: var(--pre-bg); color: var(--fg); border: 1px solid var(--border);
  border-radius: 6px; padding: 4px 12px; font-size: 13px; font-weight: 600; }
"""

THEME_JS = """
<script>
(function () {
  var root = document.documentElement;
  function apply(t) { root.setAttribute('data-theme', t); }
  apply(window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
  window.toggleTheme = function () {
    apply(root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark');
  };
})();
</script>
"""

md = markdown.Markdown(extensions=["tables", "fenced_code", "toc"])

sections = []
sections.append('<nav><a href="#tree">Files</a><a href="#readme">README.md</a>'
                '<a href="#contributing">CONTRIBUTING.md</a>'
                '<a href="#security">SECURITY.md</a>'
                '<a href="#license">LICENSE</a></nav>')
sections.append('<button id="themeToggle" onclick="toggleTheme()">Light / Dark</button>')
sections.append('<div class="wrap">')
sections.append('<h1 id="tree">Toolwisz \u2014 repository preview</h1>'
                '<p class="meta">Branch <b>main</b> \u00b7 %d tracked files \u00b7 rendered as GitHub would show it</p>' % len(tracked))
sections.append('<div class="filebox"><div class="filehead">\U0001F4C2 Repo files (tracked in git)</div>'
                '<div class="filebody">' + tree_html(build_tree(tracked)) + '</div></div>')

for fname in FILES:
    text = (ROOT / fname).read_text(encoding="utf-8")
    md.reset()
    if fname.endswith(".md"):
        body = md.convert(text)
    else:
        body = "<pre><code>" + text.replace("&", "&amp;").replace("<", "&lt;") + "</code></pre>"
    anchor = fname.split(".")[0].lower()
    sections.append('<div class="filebox"><div class="filehead" id="%s">\U0001F4C4 %s</div>'
                    '<div class="filebody">%s</div></div>' % (anchor, fname, body))

sections.append('</div>')
html = ("<!DOCTYPE html><html><head><meta charset='utf-8'>"
        "<title>Toolwisz \u2014 GitHub-style preview</title><style>" + CSS + "</style>"
        "</head><body>" + "".join(sections) + THEME_JS + "</body></html>")

out = ROOT / "repo-preview-2026-12-15.html"
out.write_text(html, encoding="utf-8")
print("wrote", out, len(html), "chars")
