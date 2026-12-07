# 1Password secret references, resolved at shell start by `op inject` (see .zshrc).
# Only references live here; values never touch disk. Item username = variable name.
export OPENAI_API_KEY='{{ op://Dotfiles/OpenAI API Key/credential }}'
export OPTOUT_IO_PKG_PAT='{{ op://Dotfiles/Optout-IO Github PAT/credential }}'
export ORY_CLOUD_OPTOUTIO_API_KEY='{{ op://Dotfiles/Optout-IO Ory Cloud API Key/credential }}'
export TEMPORAL_CLOUD_OPTOUTIO_API_KEY='{{ op://Dotfiles/Optout-IO Temporal Cloud API Key/credential }}'
export AWS_OPTMEOUT_USER_ACCESS_KEY='{{ op://Dotfiles/Optout-IO AWS Access Key/credential }}'
export AWS_OPTMEOUT_USER_SECRET_KEY='{{ op://Dotfiles/Optout-IO AWS Secret Key/credential }}'
