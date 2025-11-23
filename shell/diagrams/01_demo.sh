#!/usr/bin/env bash

function test_scope() {
    local var_local="I am local virable"
    echo "Inside function: ${var_local}"
}

test_scope
echo "Outside function: ${var_local}"  # This will cause an error because var_local is not defined here



var_01="${var_02:=false}"
echo "var_01: ${var_01}"
echo "var_02: ${var_02}"


username="${USERNAME:-shadow}"
echo "Username: ${username}"

user="${USER:=naive}"
echo "User: ${user}"

user_alternate="${user:+root_test}"
echo "User Alternate: ${user_alternate}"

user_alternate2="${user_test:+root_test2}"
echo "User Alternate2: ${user_alternate2}"

user_alternate3="${user_test+root_test3}"
echo "User Alternate3: ${user_alternate3}"



# api_key="${API_KEY:?Error: APIKEY is not set or is empty}"
# echo "API Key: ${api_key}"


function validate_arg() {
    local arg1="$1"
    : "${arg1:?Error: arg1 is required and cannot be empty}"
    echo "\$_ is: $_"
    echo "Argument is valid: ${arg1}"
}

validate_arg "test_value"
# validate_arg ""  # Uncommenting this line will cause the script to exit with an error


dev_url="https://dev.api.com"
prod_url="https://prod.api.com"

function get_url() {
    local env="$1"
    local url="${env,,}_url"  # Convert to lowercase and append _url
    echo "URL for ${env}: ${!url}"
}

get_url "DEV"
get_url "dev"
get_url "PROD"
get_url "TEST"  # This will not find a corresponding variable and will return an empty string


# readonly LOG_LEVEL_INFO=0
# readonly LOG_LEVEL_WARN=1
# readonly LOG_LEVEL_ERROR=2

# CURRENT_LOG_LEVEL=${LOG_LEVEL:=$LOG_LEVEL_INFO}

# function log() {
#     if [ $# -eq 0 ];then
#         return
#     fi
#     local level
#     local message
#     if [[ "$1" =~ ^[0-9]+$ ]];then
#         level="$1"
#         shift
#         local message="$*"
#     else
#         level="$LOG_LEVEL_INFO"
#         local message="$*"
#     fi
#     timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

#     if [ "$level" -ge "$CURRENT_LOG_LEVEL" ]; then
#         local level_name
#         case "$level" in
#             "$LOG_LEVEL_INFO") level_name="INFO";;
#             "$LOG_LEVEL_WARN") level_name="WARN";;
#             "$LOG_LEVEL_ERROR") level_name="ERROR";;
#             *) level_name="UNKNOWN";;
#         esac

#         echo "[${timestamp}] [${level_name}] ${message}"
#     fi
# }

# log "$LOG_LEVEL_INFO" "This is an info message." "info_test"
# log "$LOG_LEVEL_WARN" "This is a warning message."
# log "$LOG_LEVEL_ERROR" "This is an error message."
# log "This is test"




readonly LOG_LEVEL_INFO=0
readonly LOG_LEVEL_WARN=1
readonly LOG_LEVEL_ERROR=2
CURRENT_LOG_LEVEL="${LOG_LEVEL:=$LOG_LEVEL_INFO}"

function log() {
    [ $# -eq 0 ] && return
    local level
    local message
    if [[ "$1" =~ ^[0-9]+$ ]]; then
        level="$1"
        shift
        message="$*"
    else
        level="$LOG_LEVEL_INFO"
        message="$*"
    fi
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

    if [ "$level" -ge "$CURRENT_LOG_LEVEL" ];then
        local level_name
        case "$level" in
            "$LOG_LEVEL_INFO") level_name="INFO";;
            "$LOG_LEVEL_WARN") level_name="WARN";;
            "$LOG_LEVEL_ERROR") level_name="ERROR";;
            *) level_name="UNKNOW"
        esac
        echo "[${timestamp}] [${level_name}] ${message}"
    fi
}

log "This is info message"
log "$LOG_LEVEL_INFO" "This is info message2"
log "$LOG_LEVEL_ERROR" "This is error message"
log "$LOG_LEVEL_WARN" "This is warn message"
log 123 "test 123"
log
log "naive"
