#!/usr/bin/env bash
set -euo pipefail

usage(){
    printf '%s\n' \
        'Usage: ./install.sh --user [--prefix ABSOLUTE_DIRECTORY]' \
        '       sudo ./install.sh --system' \
        '' \
        'Install Jogging, desktop entry and icon without downloads.' \
        'Required distribution packages are listed at README.md.'
}

fail(){
    printf 'jogging installer: %s\n' "${*}" >&2
    exit 1
}

mode=''
custom_prefix=''
while ((${#})); do
    case "${1}" in
        --user|--system)
            [[ -z "${mode}" ]] || fail 'Choose exactly one installation mode.'
            mode="${1}"
            shift
            ;;
        --prefix)
            ((${#} >= 2)) || fail '--prefix requires an absolute directory.'
            [[ -z "${custom_prefix}" && -n "${2}" ]] || fail 'Specify one non-empty prefix.'
            custom_prefix="${2}"
            shift 2
            ;;
        -h|--help) usage; exit 0 ;;
        *) fail "Unknown argument: ${1}" ;;
    esac
done
[[ -n "${mode}" ]] || { usage >&2; exit 2; }
if [[ "${mode}" == '--system' ]]; then
    [[ ${EUID} -eq 0 ]] || fail 'Use sudo ./install.sh --system.'
    [[ -z "${custom_prefix}" ]] || fail '--prefix requires --user.'
    install_prefix='/usr/local'
    environment_directory='/opt/jogging/venv'
else
    [[ ${EUID} -ne 0 ]] || fail 'Run --user without sudo.'
    install_prefix="${custom_prefix:-${HOME}/.local}"
    [[ "${install_prefix}" == /* ]] || fail '--prefix must be absolute.'
    [[ "${install_prefix}" != *$'\n'* && "${install_prefix}" != *$'\r'* && "${install_prefix}" != *$'\t'* && "${install_prefix}" != *'%'* ]] || fail 'The prefix must contain no line breaks, tabs or percent signs.'
    install_prefix="$(realpath -m -- "${install_prefix}")"
    [[ "${install_prefix}" != '/' ]] || fail 'The filesystem root cannot be an installation prefix.'
    environment_directory="${install_prefix}/share/jogging/venv"
fi

source_directory="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
application_id='io.github.wdbm.jogging'
launcher_path="${install_prefix}/bin/jogging"
applications_directory="${install_prefix}/share/applications"
icon_directory="${install_prefix}/share/icons/hicolor/scalable/apps"
for command in /usr/bin/python3 install ln mktemp realpath readlink desktop-file-validate update-desktop-database; do
    command -v "${command}" >/dev/null || fail "Missing ${command}; see README.md."
done
for filename in jogging pyproject.toml README.md MANIFEST.in keyboard.svg install.sh LICENSE; do
    [[ -f "${source_directory}/${filename}" ]] || fail "Missing ${filename}."
done
if [[ -e "${launcher_path}" || -L "${launcher_path}" ]]; then
    [[ -L "${launcher_path}" && "$(readlink -- "${launcher_path}")" == "${environment_directory}/bin/jogging" ]] ||
        fail "${launcher_path} is not managed by this installer. Choose another prefix."
fi
[[ ! -L "${environment_directory}" ]] || fail 'The environment directory must not be a symbolic link.'
if [[ -e "${environment_directory}" && ! -f "${environment_directory}/.jogging-install" ]]; then
    fail "${environment_directory} exists without an installer marker. Choose another prefix."
fi
/usr/bin/python3 -I "${source_directory}/jogging" --check-dependencies
/usr/bin/python3 -I -c 'import setuptools, wheel, venv, ensurepip' ||
    fail 'Install python3-setuptools, python3-wheel and python3-venv.'

staging_directory="$(mktemp -d -t jogging-install-XXXXXXXX)"
cleanup(){
    # Only the private directory returned by mktemp is removed.
    rm -rf -- "${staging_directory}"
}
trap cleanup EXIT
for filename in jogging pyproject.toml README.md MANIFEST.in keyboard.svg install.sh LICENSE; do
    install -m644 -- "${source_directory}/${filename}" "${staging_directory}/${filename}"
done
printf 'Installing Jogging at %s\n' "${environment_directory}"
install -d -- "${environment_directory}"
install -m644 /dev/null "${environment_directory}/.jogging-install"
/usr/bin/python3 -I -m venv --system-site-packages "${environment_directory}"
"${environment_directory}/bin/python" -I -m pip install \
    --disable-pip-version-check --no-cache-dir --no-index --no-build-isolation \
    --no-deps --upgrade --force-reinstall "${staging_directory}"
"${environment_directory}/bin/jogging" --check-dependencies
"${environment_directory}/bin/jogging" --desktop-entry "${launcher_path}" \
    > "${staging_directory}/${application_id}.desktop"
desktop-file-validate "${staging_directory}/${application_id}.desktop"

install -d -- "${install_prefix}/bin" "${applications_directory}" "${icon_directory}"
ln -sfn -- "${environment_directory}/bin/jogging" "${launcher_path}"
install -m644 -- "${source_directory}/keyboard.svg" "${icon_directory}/${application_id}.svg"
install -m644 -- "${staging_directory}/${application_id}.desktop" "${applications_directory}/${application_id}.desktop"
update-desktop-database "${applications_directory}"
if command -v gtk-update-icon-cache >/dev/null; then
    gtk-update-icon-cache --force --ignore-theme-index "${install_prefix}/share/icons/hicolor" ||
        printf '%s\n' 'The icon cache could not be refreshed; the SVG icon is installed.' >&2
fi
printf '\nInstalled. Launch with: %s\n' "${launcher_path}"
