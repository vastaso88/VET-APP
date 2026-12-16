#!/usr/bin/env bash

# Vercel: 0 skips the build, 1 continues.
if [[ "${VERCEL_ENV:-}" != preview || -z "${VERCEL_GIT_PREVIOUS_SHA:-}" ]]; then
  exit 1
fi

if git diff --quiet --no-renames "${VERCEL_GIT_PREVIOUS_SHA}" HEAD -- \
  ':/' ':(top,exclude)apps/mobile_app/'; then
  echo "Skipping preview because no files outside apps/mobile_app changed."
  exit 0
fi

exit 1
