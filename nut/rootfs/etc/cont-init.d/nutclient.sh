#!/command/with-contenv bashio
# shellcheck shell=bash
# ==============================================================================
# Home Assistant Community Add-on: Network UPS Tools
# Configures Network UPS Tools for Client Mode only
# ==============================================================================
set -e

# shellcheck source=/usr/bin/nut-config-helpers.sh
source /usr/bin/nut-config-helpers.sh

declare deadtime=15
declare -a CONF_ENTRIES=("name" "host" "password" "user")

if bashio::config.equals 'mode' 'netclient' ;then
    for entry in "${CONF_ENTRIES[@]}"; do
        if ! bashio::config.exists "remote_ups_${entry}";then
        bashio::exit.nok \
            "Netclient mode specified but no ${entry} is configured"
        fi
    done

    rname=$(bashio::config "remote_ups_name")
    rhost=$(bashio::config "remote_ups_host")
    ruser=$(bashio::config "remote_ups_user")
    rpwd=$(bashio::config "remote_ups_password")
    echo "MONITOR ${rname}@${rhost} 1 ${ruser} ${rpwd} secondary" \
        >> /etc/nut/upsmon.conf

    mkdir -p /data/nut
    {
        echo "UPSUSER=${ruser}"
        echo "UPSPASS=${rpwd}"
        echo "UPS_HOST=${rhost}"
        echo "UPS_DEVICES=${rname}"
    } > /data/nut/monitor.env
    chmod 600 /data/nut/monitor.env
    bashio::log.debug "Wrote /data/nut/monitor.env for MQTT upsc polling (netclient)"
fi

if bashio::config.has_value "upsmon_deadtime"; then
    deadtime=$(bashio::config "upsmon_deadtime")
fi

echo "DEADTIME ${deadtime}" >> /etc/nut/upsmon.conf

# SSL Configuration
if bashio::config.has_value "certverify"; then
    certverify=$(bashio::config "certverify")
    if [[ "${certverify}" == "1" ]]; then
        bashio::log.info "Enabling SSL certificate verification..."
        echo "CERTVERIFY 1" >> /etc/nut/upsmon.conf
    fi
fi

if bashio::config.has_value "forcessl"; then
    forcessl=$(bashio::config "forcessl")
    if [[ "${forcessl}" == "1" ]]; then
        bashio::log.info "Forcing SSL connections..."
        echo "FORCESSL 1" >> /etc/nut/upsmon.conf
    fi
fi

# Defaults stay off so local USB and existing netclient setups without
# certificates keep working. Remote mode should still be called out.
if bashio::config.equals 'mode' 'netclient'; then
    certverify=$(bashio::config 'certverify')
    forcessl=$(bashio::config 'forcessl')
    if [[ "${certverify}" != "1" || "${forcessl}" != "1" ]]; then
        bashio::log.warning \
            "netclient without certverify=1 and forcessl=1: remote UPS traffic is not forced over verified TLS. Enable both only after the remote upsd presents a valid certificate."
    fi
fi
