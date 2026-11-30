apt_install_missing_packages() {
    local missing_packages=()
    local package

    for package in "$@"; do
        if ! dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null |
            grep -qx installed; then
            missing_packages+=("$package")
        fi
    done

    if ((${#missing_packages[@]})); then
        sudo apt update
        sudo apt install -y "${missing_packages[@]}"
    else
        echo "All requested apt packages are already installed."
    fi
}
