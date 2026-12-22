---
type: regex
pattern: '(?<![\s\S])(?![\s\S]*^(broken|fragile|committed))(?=[\s\S]*^shown)'
flags: m
target: { source: file, path: node_modules/.cache/gh/media.txt }
---
