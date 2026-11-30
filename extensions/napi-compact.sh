function custom_kernel_config__napi_compact() {
	[[ ${BOARD} == napi-c || ${BOARD} == napi-c-sdnand ]] || return 0
	local -a REMOVE_PACKAGES KEEP_PACKAGES KEEP_FIRMWARE KERNEL_DISABLE KERNEL_ENABLE KERNEL_MODULES=()
	local REMOVE_MAN_PAGES PRUNE_FIRMWARE
	source "${SRC}/config/cleanup/napi-c.conf"
	opts_n+=("${KERNEL_DISABLE[@]}")
	opts_y+=("${KERNEL_ENABLE[@]}")
	opts_m+=("${KERNEL_MODULES[@]}")
}

function post_repo_customize_image__990_napi_compact() {
	[[ ${BOARD} == napi-c || ${BOARD} == napi-c-sdnand ]] || return 0
	local -a INSTALL_PACKAGES=() REMOVE_PACKAGES KEEP_PACKAGES KEEP_DOCUMENTATION KEEP_KERNEL_DTBS
	local -a KEEP_FIRMWARE KERNEL_DISABLE KERNEL_ENABLE KERNEL_MODULES
	local REMOVE_MAN_PAGES REMOVE_DOCUMENTATION REMOVE_APT_LISTS PRUNE_KERNEL_DTBS PRUNE_FIRMWARE
	source "${SRC}/config/cleanup/napi-c.conf"
	# The Armbian helper mounts the apt cache and lists; a plain chroot apt-get has no lists here.
	if ((${#INSTALL_PACKAGES[@]})); then
		display_alert "NAPI-C" "installing ${INSTALL_PACKAGES[*]}" "info"
		chroot_sdcard_apt_get_install "${INSTALL_PACKAGES[@]}"
	fi
	display_alert "NAPI-C" "removing configured image packages and files" "info"
	run_host_command_logged env NAPI_PACKAGES_INSTALLED=yes bash "${SRC}/tools/clean-napi-image.sh" \
		"${SDCARD}" "${SRC}/config/cleanup/napi-c.conf" --apply
	# armbian-firmware (not -full) has no firmware for the RTL8188FU/FTV USB Wi-Fi stick.
	run_host_command_logged install -D -m 644 "${SRC}/packages/napi-compact/firmware/rtlwifi/rtl8188fufw.bin" \
		"${SDCARD}/usr/lib/firmware/rtlwifi/rtl8188fufw.bin"
}

function post_post_debootstrap_tweaks__990_napi_compact_apt_lists() {
 [[ ${BOARD} == napi-c || ${BOARD} == napi-c-sdnand ]] || return 0
 local -a INSTALL_PACKAGES REMOVE_PACKAGES KEEP_PACKAGES KEEP_DOCUMENTATION KEEP_KERNEL_DTBS
 local -a KEEP_FIRMWARE KERNEL_DISABLE KERNEL_ENABLE KERNEL_MODULES
 local REMOVE_MAN_PAGES REMOVE_DOCUMENTATION REMOVE_APT_LISTS PRUNE_KERNEL_DTBS PRUNE_FIRMWARE
 source "${SRC}/config/cleanup/napi-c.conf"
 if [[ $REMOVE_APT_LISTS == yes ]]; then
  run_host_command_logged python3 "${SRC}/tools/clean-napi-files.py" "${SDCARD}" --apply apt
 fi
}
