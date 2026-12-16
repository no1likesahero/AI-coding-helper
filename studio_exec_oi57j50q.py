import os, zipfile

SKIP_DIRS = {'moby-verify', '.unsloth_attachments'}  # 136 MB scratch clone; sandbox-internal attachments
root = '.'
out = 'Toolwisz-handoff-2026-12-15.zip'
if os.path.exists(out):
    os.remove(out)

count = 0
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for f in filenames:
            if f == out:
                continue
            p = os.path.join(dirpath, f)
            z.write(p, os.path.relpath(p, root))
            count += 1

print(f'{count} files, {os.path.getsize(out)/1024/1024:.1f} MB')
# sanity: key files present?
names = zipfile.ZipFile(out).namelist()
for must in ['.git/HEAD', 'README.md', 'LICENSE', 'SECURITY.md', 'CONTRIBUTING.md',
             'docs/guides/gnome-ubuntu-on-windows.md', 'session-log-2026-12-15.md',
             'toolwisz-repo-2026-12-15.bundle', 'assets/logo.svg']:
    print(('OK  ' if must in names else 'MISS'), must)
print('moby-verify excluded:', not any(n.startswith('moby-verify') for n in names))