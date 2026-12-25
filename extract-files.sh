#!/bin/bash
#
# Copyright (C) 2018-2020 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

set -e

DEVICE=RMX2185
VENDOR=realme

usage() {
    cat <<EOF
Usage: ${0##*/} [options] [source]

Extract proprietary files from a dump directory or adb (default).

  -h, --help          Show this help and exit
  -n, --no-cleanup    Keep existing vendor files
  -k, --kang          Pass --kang to extract-utils
  -s, --section NAME  Extract only this section and keep existing vendor files
EOF
}

usage_error() {
    echo "$1" >&2
    usage >&2
    exit 2
}

# Default to sanitizing the vendor folder before extraction
CLEAN_VENDOR=true
SRC=""
KANG=""
SECTION=""

while [ "${#}" -gt 0 ]; do
    case "${1}" in
        -h | --help )
                usage
                exit 0
                ;;
        -n | --no-cleanup )
                CLEAN_VENDOR=false
                ;;
        -k | --kang )
                KANG="--kang"
                ;;
        -s | --section )
                if [[ $# -lt 2 || $2 == -* || ! $2 =~ [^[:space:]] ]]; then
                    usage_error "Expected a section name after ${1}"
                fi
                SECTION="${2}"
                shift
                CLEAN_VENDOR=false
                ;;
        -* )
                usage_error "Unknown option ${1}"
                ;;
        * )
                if [[ -n "${SRC}" || ! $1 =~ [^[:space:]] ]]; then
                    usage_error "Expected a single non-empty source"
                fi
                SRC="${1}"
                ;;
    esac
    shift
done

if [ -z "${SRC}" ]; then
    SRC="adb"
fi

# Load extract_utils only after validating the arguments.
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

ANDROID_ROOT="${MY_DIR}"/../../..

HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
source "${HELPER}"

# Initialize the helper
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}" true "${CLEAN_VENDOR}"

extract "${MY_DIR}/proprietary-files.txt" "${SRC}" \
        "${KANG}" --section "${SECTION}"

"${MY_DIR}/setup-makefiles.sh"
