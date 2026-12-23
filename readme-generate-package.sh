#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

OUTPUT_FILE="readme.md"

validate_non_empty "PROJECT_NAME" "$PROJECT_NAME"

FILES=$(tree src/ | grep -v index.ts | sed -e :a -e '$d;N;2,2ba' -e 'P;D')

cat > "$OUTPUT_FILE" <<EOF
# $PROJECT_NAME

## Configuration:

Clone the repository

\`\`\`
git clone git@github.com:bgord/$PROJECT_NAME.git --recurse-submodules
\`\`\`

Install packages

\`\`\`
bun i
\`\`\`

Run the tests

\`\`\`
./bgord-scripts/test.sh
\`\`\`

## Files:

\`\`\`
$FILES
\`\`\`

EOF

git add "$OUTPUT_FILE"
