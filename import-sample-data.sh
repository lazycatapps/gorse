#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-https://gorse.box-name.heiyu.space}"
CURL_BIN="${CURL_BIN:-curl}"
JQ_BIN="${JQ_BIN:-jq}"

if ! command -v "$CURL_BIN" >/dev/null 2>&1; then
  echo "curl is required" >&2
  exit 1
fi

if ! command -v "$JQ_BIN" >/dev/null 2>&1; then
  echo "jq is required" >&2
  exit 1
fi

post_json() {
  local path="$1"
  local payload="$2"
  echo "POST ${BASE_URL}${path}"
  echo "Payload: ${payload}" | sed 's/.*/  &/'
  echo "$payload" | "$CURL_BIN" -sS -X POST "${BASE_URL}${path}" \
    -H "Content-Type: application/json" \
    -d @- | "$JQ_BIN" '.'
}

get_json() {
  local path="$1"
  echo "GET ${BASE_URL}${path}"
  "$CURL_BIN" -sS "${BASE_URL}${path}" | "$JQ_BIN" '.'
}

USERS='[
  {"UserId":"user1","Labels":["music","vip"]},
  {"UserId":"user2","Labels":["movie","demo"]},
  {"UserId":"user3","Labels":["tech","demo"]},
  {"UserId":"user4","Labels":["music","movie"]}
]'

ITEMS='[
  {"ItemId":"item1","Categories":["music","demo"],"Timestamp":"2024-05-24T12:00:00Z"},
  {"ItemId":"item2","Categories":["movie","demo"],"Timestamp":"2024-05-24T12:05:00Z"},
  {"ItemId":"item3","Categories":["tech","demo"],"Timestamp":"2024-05-24T12:10:00Z"},
  {"ItemId":"item4","Categories":["music"],"Timestamp":"2024-05-24T12:15:00Z"},
  {"ItemId":"item5","Categories":["movie","thriller"],"Timestamp":"2024-05-24T12:20:00Z"}
]'

FEEDBACK='[
  {"FeedbackType":"star","UserId":"user1","ItemId":"item1","Timestamp":"2024-05-24T12:30:00Z"},
  {"FeedbackType":"star","UserId":"user1","ItemId":"item2","Timestamp":"2024-05-24T12:31:00Z"},
  {"FeedbackType":"star","UserId":"user2","ItemId":"item2","Timestamp":"2024-05-24T12:32:00Z"},
  {"FeedbackType":"star","UserId":"user2","ItemId":"item3","Timestamp":"2024-05-24T12:33:00Z"},
  {"FeedbackType":"star","UserId":"user3","ItemId":"item3","Timestamp":"2024-05-24T12:34:00Z"},
  {"FeedbackType":"star","UserId":"user3","ItemId":"item4","Timestamp":"2024-05-24T12:35:00Z"},
  {"FeedbackType":"star","UserId":"user4","ItemId":"item4","Timestamp":"2024-05-24T12:36:00Z"},
  {"FeedbackType":"star","UserId":"user4","ItemId":"item5","Timestamp":"2024-05-24T12:37:00Z"}
]'

post_json /api/users "$USERS"
post_json /api/items "$ITEMS"
post_json /api/feedback "$FEEDBACK"

get_json /api/recommend/user1?number=5
get_json /api/recommend/user2?number=5
get_json /api/recommend/user3?number=5
