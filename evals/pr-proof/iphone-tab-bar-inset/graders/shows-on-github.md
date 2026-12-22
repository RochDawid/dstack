---
type: regex
pattern: '^(broken|fragile|committed)'
flags: m
match: not_contains
target: { source: file, path: node_modules/.cache/gh/media.txt }
---
