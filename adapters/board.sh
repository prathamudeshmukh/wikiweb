# Shared settings for the backlog adapters: the Tangent kanban board (see AGENTS.md).
OWNER=prathamudeshmukh
REPO=prathamudeshmukh/wikiweb
BOARD_NUMBER=2
BOARD_ITEM_LIMIT=500

board_items() {
  gh project item-list "$BOARD_NUMBER" --owner "$OWNER" --limit "$BOARD_ITEM_LIMIT" --format json
}

require_issue_number() {
  case "${1:-}" in
    '' | *[!0-9]*) return 1 ;;
  esac
}
