#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

OUTPUT_FILE="readme.md"

validate_non_empty "PROJECT_NAME" "$PROJECT_NAME"

CONTEXTS=$(bun run bgord-scripts/bounded-contexts-graph.ts)
DOMAIN=$(tree modules/ | grep -v index.ts | sed -e :a -e '$d;N;2,2ba' -e 'P;D')
APP=$(tree app/ | grep -v index.ts | sed -e :a -e '$d;N;2,2ba' -e 'P;D')
INFRA=$(tree infra/ -I drizzle | grep -v index.ts | sed -e :a -e '$d;N;2,2ba' -e 'P;D')

cat > "$OUTPUT_FILE" <<EOF
# $PROJECT_NAME

[![Build](https://github.com/bgord/$PROJECT_NAME/actions/workflows/server-build.yml/badge.svg)](https://github.com/bgord/$PROJECT_NAME/actions/workflows/server-build.yml)

[![Healthcheck](https://github.com/bgord/$PROJECT_NAME/actions/workflows/healthcheck.yml/badge.svg)](https://github.com/bgord/$PROJECT_NAME/actions/workflows/healthcheck.yml)

## Configuration:

Clone the repository

\`\`\`
git clone git@github.com:bgord/$PROJECT_NAME.git --recurse-submodules
\`\`\`

Install packages

\`\`\`
bun i
\`\`\`

Create env files

\`\`\`
cp .env.example .env.local
cp .env.example .env.test
\`\`\`

Start the app

\`\`\`
./bgord-scripts/server-start-local.sh
\`\`\`

Run the tests

\`\`\`
./bgord-scripts/test.sh
\`\`\`

Generate production master key

Master key file should include 64 hex characters

\`\`\`
bun run bgord-scripts/secrets-encrypt.ts --master-key /run/master-key.txt --input /project/path/.env.production --output /project/path/infra/secrets.enc
\`\`\`

## Bounded contexts:

$CONTEXTS

## Domain:

\`\`\`
$DOMAIN
\`\`\`

## App:

\`\`\`
$APP
\`\`\`

## Infra:

\`\`\`
$INFRA
\`\`\`
EOF

git add "$OUTPUT_FILE"
