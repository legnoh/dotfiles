#!/usr/bin/env zsh

set -e

GITCLONE_ROOTDIR=$HOME/code/github.com/legnoh/dotfiles
PLAYBOOK="${1:-"site.yml"}"

cat << 'EOF'
######################################################################
 _                        _        __  _       _    __ _ _           
| | ___  __ _ _ __   ___ | |__    / /_| | ___ | |_ / _(_) | ___  ___ 
| |/ _ \/ _` | '_ \ / _ \| '_ \  / / _` |/ _ \| __| |_| | |/ _ \/ __|
| |  __/ (_| | | | | (_) | | | |/ / (_| | (_) | |_|  _| | |  __/\__ \
|_|\___|\__, |_| |_|\___/|_| |_/_/ \__,_|\___/ \__|_| |_|_|\___||___/
        |___/                                                        
######################################################################

EOF

# Choose optional groups before prompting for credentials.
OPTION_LABELS=(
  "Private apps (BetterZip, Discord, OBS Studio)"
  "GUI apps (1Password, Chrome, Notion, RapidAPI, Slack, Zoom, Keynote, Numbers, Pages, Kindle, Pixelmator Pro, Raycast, VS Code, ChatGPT, Codex)"
  "Device software and drivers (Elgato Wave Link, Elgato Stream Deck, Dell U4025QW utilities, Logi Options+, ScanSnap Home)"
  "MCP servers (UniFi MCP Server, requires 1Password and Codex)"
)
OPTION_TAGS=(install_private_casks gui device_driver mcp_server)
OPTION_MARKS=(x x x x)

while true; do
  echo "Required roles are always included."
  echo "Enter a number to toggle an option, or press Enter to continue."
  for index in {1..4}; do
    printf '  %s. [%s] %s\n' "$index" "${OPTION_MARKS[index]}" "${OPTION_LABELS[index]}"
  done
  printf '> '
  IFS= read -r selection || exit 1
  case "$selection" in
    '')
      break
      ;;
    1|2|3|4)
      if [[ "${OPTION_MARKS[selection]}" == x ]]; then
        OPTION_MARKS[selection]=' '
      else
        OPTION_MARKS[selection]=x
      fi
      ;;
    *)
      echo "Choose a number from 1 to 4."
      ;;
  esac
done

# Read credentials and account preferences.
echo -n "🔐 What's your sudo password?: " && read -s BECOME_PASSWORD
echo ""
echo -n "🐙 What's your github.com username? [$USER]: " && read GITHUB_USERNAME
export BECOME_PASSWORD
BECOME_PASS_FILE=$(mktemp "${TMPDIR:-/tmp}/dotfiles-become.XXXXXXXX")
export BECOME_PASS_FILE
trap 'rm -f -- "$BECOME_PASS_FILE"' EXIT
printf '%s\n' "$BECOME_PASSWORD" > "$BECOME_PASS_FILE"

cat << 'EOF'

######################################################################
                           😎 Gotcha!!!! 😎                           
######################################################################

EOF

# Get dotfiles playbook
echo "# 🌐 Clone dotfiles playbooks..."
if [[ ! -d "${GITCLONE_ROOTDIR}" ]]; then
  git clone https://github.com/legnoh/dotfiles.git ${GITCLONE_ROOTDIR}
  echo "--> 👍 git clone process was successfull!"
else
  echo "--> 👍 git repo has already cloned!"
fi
cd ${GITCLONE_ROOTDIR}
echo ""

# Download Collection
echo "# Download Collection..."
ansible-galaxy collection install --upgrade legnoh.dotfiles
echo "--> 👍 download collection process was successfull!"
echo ""

OPTIONS=("--become-password-file=${BECOME_PASS_FILE}")

# create extra-vars
if [[ "${GITHUB_USERNAME}" != "" ]]; then
  OPTIONS+=("--extra-vars=install_git_packages_github_username=${GITHUB_USERNAME}")
fi

# Include the required roles and each selected optional group.
RUN_TAGS=(required)
for index in {1..4}; do
  if [[ "${OPTION_MARKS[index]}" == x ]]; then
    RUN_TAGS+=("${OPTION_TAGS[index]}")
  fi
done
OPTIONS+=("--tags=${(j:,:)RUN_TAGS}")

# Private apps also carry the gui tag.
if [[ "${OPTION_MARKS[1]}" != x ]]; then
  OPTIONS+=("--skip-tags=install_private_casks")
fi

# Execute
echo "# 🏃 execute playbooks..."
echo "  --> 📕 Playbook: ${PLAYBOOK}"
echo "  --> 🛠️ Options: ${OPTIONS[@]}"
set +e
ansible-playbook ${PLAYBOOK} "${OPTIONS[@]}"
result=$?
set -e

echo ""

# Finish
if [[ "$result" == "0" ]]; then
  echo "# 🏁 FINISH!!!"
  echo "🎉🎉🎉 Congrats! Your dotfile operation was done successfully! 🎉🎉🎉"
  echo "🙏 After gui settings, PLEASE REBOOT your machine!!👋"
else
  echo "# 🚨 ERROR..."
  echo "Setup machine process was failed...🫨"
  exit 1
fi
