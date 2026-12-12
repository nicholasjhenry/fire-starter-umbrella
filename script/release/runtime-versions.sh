# shellcheck shell=bash
#
# Sourced by the release tasks, not run directly. Reads the Elixir and OTP
# versions from .tool-versions, their only source, as Docker build arguments
# for apps/fire_starter_web/Dockerfile.

elixir_version=$(awk '$1 == "elixir" { sub(/-otp-.*/, "", $2); print $2 }' .tool-versions)
otp_version=$(awk '$1 == "erlang" { print $2 }' .tool-versions)

if [ -z "$elixir_version" ] || [ -z "$otp_version" ]; then
  echo "error: .tool-versions must list elixir and erlang" >&2
  exit 1
fi

# shellcheck disable=SC2034 # used by the scripts that source this file
runtime_build_args=(
  --build-arg "ELIXIR_VERSION=${elixir_version}"
  --build-arg "OTP_VERSION=${otp_version}"
)
