---
type: regex
pattern: '^(?=[\s\S]*Invalid input\.)(?=[\s\S]*Enter the 16 digits)(?=[\s\S]*Transaction failed)(?=[\s\S]*Your bank declined)'
target: { source: file, path: node_modules/.cache/gh/body.md }
---
