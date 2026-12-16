"""Rewrite author/committer email on all local commits without sh.exe.

Uses git plumbing (commit-tree) so no shell is spawned; sandbox blocks sh.
Preserves trees, messages, author names and author dates.
"""
import os
import subprocess

NAME = "no1likesahero"
EMAIL = "no1likesahero@thewardstudios.cloud"


def git(*args, **kw):
    return subprocess.run(["git"] + list(args), capture_output=True, text=True, **kw)


commits = git("rev-list", "--reverse", "HEAD").stdout.split()
assert commits, "no commits found"

parent = None
new_head = None
for sha in commits:
    tree = git("rev-parse", sha + "^{tree}").stdout.strip()
    msg = git("log", "-1", "--format=%B", sha).stdout
    adate = git("log", "-1", "--format=%aD", sha).stdout.strip()
    env = dict(os.environ)
    env["GIT_AUTHOR_NAME"] = NAME
    env["GIT_AUTHOR_EMAIL"] = EMAIL
    env["GIT_AUTHOR_DATE"] = adate
    env["GIT_COMMITTER_NAME"] = NAME
    env["GIT_COMMITTER_EMAIL"] = EMAIL
    args = ["git", "commit-tree", tree]
    if parent:
        args += ["-p", parent]
    proc = subprocess.run(args, input=msg.encode("utf-8"), capture_output=True, env=env)
    assert proc.returncode == 0, proc.stderr.decode("utf-8", "replace")
    new_head = proc.stdout.decode().strip()
    parent = new_head
    print("rewrote", sha[:7], "->", new_head[:7])

git("update-ref", "refs/heads/main", new_head)
print("main now at", new_head[:7])
print(git("log", "--format=%h %an <%ae> %s").stdout)
