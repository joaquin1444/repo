#!/bin/bash

URL_GITLAB="https://gitlab.com/vladihl01/pandascript/-/raw/main/PandaScript/Otros/ejecutar/msg"
URL_DROPBOX="https://github.com/joaquin1444/repo/raw/main/sdsd.rar"
DIR_ADM="/etc/adm-lite"
TMP_RAR="/tmp/sdsd.rar"

get_real_ip() {
    local ip
    ip=$(curl -4 -s --connect-timeout 5 https://api.ipify.org || \
         curl -4 -s --connect-timeout 5 https://ifconfig.me || \
         curl -4 -s --connect-timeout 5 https://icanhazip.com)
    echo "$ip" | tr -d '[:space:]'
}

{
    timedatectl set-ntp true > /dev/null 2>&1

    if ! command -v unrar &> /dev/null; then
        DEBIAN_FRONTEND=noninteractive apt-get update -y
        DEBIAN_FRONTEND=noninteractive apt-get install unrar -y
    fi

    wget -4 -q --no-check-certificate --no-dns-cache --tries=3 --timeout=10 -O "$TMP_RAR" "$URL_DROPBOX"

    # 3a. Pasar el conteo viejo a su lugar nuevo (solo la primera vez)
    mkdir -p /var/lib/pandascript
    if [ -f "$DIR_ADM/datausage.dat" ] && [ ! -L "$DIR_ADM/datausage.dat" ] && [ ! -s /var/lib/pandascript/datausage.dat ]; then
        cp -f "$DIR_ADM/datausage.dat" /var/lib/pandascript/datausage.dat
    fi

    # 3. Limpieza: conserva usuarios, conteo de datos, banner dinámico y bloqueados
    if [ -d "$DIR_ADM" ]; then
        find "$DIR_ADM" -mindepth 1 -maxdepth 1 \
            ! -name "userDIR" ! -name "datausage.dat" ! -name "banner-custom.txt" ! -name "bloqueados" \
            -exec rm -rf {} +
    else
        mkdir -p "$DIR_ADM"
    fi

    # 4. Extracción (-o- = no pisa los archivos conservados)
    if [ -f "$TMP_RAR" ]; then
        unrar x -o- -inul "$TMP_RAR" "$DIR_ADM/"
    fi

    rm -f /usr/bin/menu /usr/bin/adm /usr/local/bin/adm

    cat <<EOF > /usr/bin/menu
#!/bin/bash
cd /etc/adm-lite && ./menu
EOF

    cat <<EOF > /usr/bin/adm
#!/bin/bash
cd /etc/adm-lite && ./menu
EOF

    cp /usr/bin/menu /usr/local/bin/adm

    chmod +x /usr/bin/menu
    chmod +x /usr/bin/adm
    chmod +x /usr/local/bin/adm
    [ -f "$DIR_ADM/menu" ] && chmod +x "$DIR_ADM/menu"
    chmod -R +x "$DIR_ADM"

    sync && echo 3 > /proc/sys/vm/drop_caches
    rm -f "$TMP_RAR"

} > /dev/null 2>&1

REAL_IP=$(get_real_ip)
clear
echo -e "\033[1;32m=================================================="
echo -e " ✅ SISTEMA RESTAURADO"
echo -e " 🌐 IP REAL: \033[1;33m${REAL_IP:-Desconocida}\033[1;32m"
echo -e " ⌨️  COMANDO: \033[1;33mmenu\033[1;32m"
echo -e "==================================================\033[0m"
