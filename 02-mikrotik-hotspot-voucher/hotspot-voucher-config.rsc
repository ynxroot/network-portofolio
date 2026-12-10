# 2026-12-10 05:19:01 by RouterOS 7.24.7
# system id = +Kdeto1rekI
#
/interface bridge
add name=bridge-LAN
add name=bridge-WAN
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=ether1-ISP
set [ find default-name=ether2 ] disable-running-check=no name=\
    ether2-Hotspot1
set [ find default-name=ether3 ] disable-running-check=no name=\
    ether3-Hotspot2
set [ find default-name=ether4 ] disable-running-check=no name=\
    ether4-Hotspot3
/ip hotspot profile
add dns-name=yanuar.net hotspot-address=10.10.10.100 name=hsprof1
/ip hotspot user profile
add name=Harian on-login=":put (\",remc,3000,1d,3000,,Disable,\"); {:local com\
    ment [ /ip hotspot user get [/ip hotspot user find where name=\"\$user\"] \
    comment]; :local ucode [:pic \$comment 0 2]; :if (\$ucode = \"vc\" or \$uc\
    ode = \"up\" or \$comment = \"\") do={ :local date [ /system clock get dat\
    e ];:local year [ :pick \$date 7 11 ];:local month [ :pick \$date 0 3 ]; /\
    sys sch add name=\"\$user\" disable=no start-date=\$date interval=\"1d\"; \
    :delay 5s; :local exp [ /sys sch get [ /sys sch find where name=\"\$user\"\
    \_] next-run]; :local getxp [len \$exp]; :if (\$getxp = 15) do={ :local d \
    [:pic \$exp 0 6]; :local t [:pic \$exp 7 16]; :local s (\"/\"); :local exp\
    \_(\"\$d\$s\$year \$t\"); /ip hotspot user set comment=\"\$exp\" [find whe\
    re name=\"\$user\"];}; :if (\$getxp = 8) do={ /ip hotspot user set comment\
    =\"\$date \$exp\" [find where name=\"\$user\"];}; :if (\$getxp > 15) do={ \
    /ip hotspot user set comment=\"\$exp\" [find where name=\"\$user\"];};:del\
    ay 5s; /sys sch remove [find where name=\"\$user\"]; :local mac \$\"mac-ad\
    dress\"; :local time [/system clock get time ]; /system script add name=\"\
    \$date-|-\$time-|-\$user-|-3000-|-\$address-|-\$mac-|-1d-|-Harian-|-\$comm\
    ent\" owner=\"\$month\$year\" source=\"\$date\" comment=\"mikhmon\"}}" \
    parent-queue=none rate-limit=1M
add name=MINGGUAN on-login=":put (\",remc,15000,7d,15000,,Disable,\"); {:local\
    \_comment [ /ip hotspot user get [/ip hotspot user find where name=\"\$use\
    r\"] comment]; :local ucode [:pic \$comment 0 2]; :if (\$ucode = \"vc\" or\
    \_\$ucode = \"up\" or \$comment = \"\") do={ :local date [ /system clock g\
    et date ];:local year [ :pick \$date 7 11 ];:local month [ :pick \$date 0 \
    3 ]; /sys sch add name=\"\$user\" disable=no start-date=\$date interval=\"\
    7d\"; :delay 5s; :local exp [ /sys sch get [ /sys sch find where name=\"\$\
    user\" ] next-run]; :local getxp [len \$exp]; :if (\$getxp = 15) do={ :loc\
    al d [:pic \$exp 0 6]; :local t [:pic \$exp 7 16]; :local s (\"/\"); :loca\
    l exp (\"\$d\$s\$year \$t\"); /ip hotspot user set comment=\"\$exp\" [find\
    \_where name=\"\$user\"];}; :if (\$getxp = 8) do={ /ip hotspot user set co\
    mment=\"\$date \$exp\" [find where name=\"\$user\"];}; :if (\$getxp > 15) \
    do={ /ip hotspot user set comment=\"\$exp\" [find where name=\"\$user\"];}\
    ;:delay 5s; /sys sch remove [find where name=\"\$user\"]; :local mac \$\"m\
    ac-address\"; :local time [/system clock get time ]; /system script add na\
    me=\"\$date-|-\$time-|-\$user-|-15000-|-\$address-|-\$mac-|-7d-|-MINGGUAN-\
    |-\$comment\" owner=\"\$month\$year\" source=\"\$date\" comment=\"mikhmon\
    \"}}" parent-queue=none rate-limit=2M
/ip pool
add name=dhcp_pool0 ranges=10.10.10.1-10.10.10.99,10.10.10.101-10.10.10.254
/ip dhcp-server
add address-pool=dhcp_pool0 interface=bridge-LAN name=dhcp1
/system script
add comment=mikhmon dont-require-permissions=no name="2026-12-10-|-02:20:45-|-\
    ynrrtu46-|-15000-|-10.10.10.98-|-02:42:85:EA:AC:00-|-7d-|-MINGGUAN-|-vc-46\
    0-12.10.26-yanua-warkop" owner=*sys policy=\
    ftp,reboot,read,write,test,romon source=2026-12-10
add comment=mikhmon dont-require-permissions=no name="2026-12-10-|-04:30:23-|-\
    ynruzk42-|-3000-|-10.10.10.98-|-02:42:85:EA:AC:00-|-1d-|-Harian-|-vc-628-1\
    2.10.26-yanuar-wifi" owner=*sys policy=ftp,reboot,read,write,test,romon \
    source=2026-12-10
/user group
add name=Mikhmon policy="read,write,sensitive,api,!local,!telnet,!ssh,!ftp,!re\
    boot,!policy,!test,!winbox,!password,!web,!sniff,!romon,!rest-api"
/interface bridge port
add bridge=bridge-WAN interface=ether1-ISP trusted=yes
add bridge=bridge-LAN interface=ether2-Hotspot1
add bridge=bridge-LAN interface=ether3-Hotspot2
add bridge=bridge-LAN interface=ether4-Hotspot3
/ip address
add address=10.10.10.100/24 interface=bridge-LAN network=10.10.10.0
/ip dhcp-client
add interface=bridge-WAN name=client1
/ip dhcp-server network
add address=10.10.10.0/24 gateway=10.10.10.100
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,8.8.4.4
/ip firewall filter
add action=passthrough chain=unused-hs-chain comment=\
    "place hotspot rules here" disabled=yes
/ip firewall nat
add action=masquerade chain=srcnat out-interface=bridge-WAN
add action=passthrough chain=unused-hs-chain comment=\
    "place hotspot rules here" disabled=yes
add action=masquerade chain=srcnat comment="masquerade hotspot network" \
    src-address=10.10.10.0/24
/ip hotspot
add address-pool=dhcp_pool0 disabled=no interface=bridge-LAN name=hotspot1 \
    profile=hsprof1
/ip hotspot user
add name=admin
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrbbk52 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrxcr32 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrmmm59 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynryfi54 \
    profile=Harian
add comment="2026-12-11 04:30:13" limit-uptime=1d name=ynruzk42 profile=\
    Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrnkh52 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrpvt53 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrhuc38 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynruhd37 \
    profile=Harian
add comment=vc-628-12.10.26-yanuar-wifi limit-uptime=1d name=ynrcnd79 \
    profile=Harian
add comment="2026-12-17 02:20:35" limit-uptime=1w name=ynrrtu46 profile=\
    MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrgtv84 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrmjh96 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrafk65 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrnkv98 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrrfy36 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrzpw23 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrbxm39 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynreba87 \
    profile=MINGGUAN
add comment=vc-460-12.10.26-yanua-warkop limit-uptime=1w name=ynrymr33 \
    profile=MINGGUAN
/system identity
set name=Wifi-Voucheran
/system logging
add action=disk prefix=-> topics=hotspot,info,debug
/system ntp client
set enabled=yes
/system ntp client servers
add address=0.id.pool.ntp.org
/system scheduler
add comment="Monitor Profile Harian" !days interval=2m14s name=Harian \
    on-event=":local dateint do={:local montharray ( \"jan\",\"feb\",\"mar\",\
    \"apr\",\"may\",\"jun\",\"jul\",\"aug\",\"sep\",\"oct\",\"nov\",\"dec\" );\
    :local days [ :pick \$d 4 6 ];:local month [ :pick \$d 0 3 ];:local year [\
    \_:pick \$d 7 11 ];:local monthint ([ :find \$montharray \$month]);:local \
    month (\$monthint + 1);:if ( [len \$month] = 1) do={:local zero (\"0\");:r\
    eturn [:tonum (\"\$year\$zero\$month\$days\")];} else={:return [:tonum (\"\
    \$year\$month\$days\")];}}; :local timeint do={ :local hours [ :pick \$t 0\
    \_2 ]; :local minutes [ :pick \$t 3 5 ]; :return (\$hours * 60 + \$minutes\
    ) ; }; :local date [ /system clock get date ]; :local time [ /system clock\
    \_get time ]; :local today [\$dateint d=\$date] ; :local curtime [\$timein\
    t t=\$time] ; :foreach i in [ /ip hotspot user find where profile=\"Harian\
    \" ] do={ :local comment [ /ip hotspot user get \$i comment]; :local name \
    [ /ip hotspot user get \$i name]; :local gettime [:pic \$comment 12 20]; :\
    if ([:pic \$comment 3] = \"/\" and [:pic \$comment 6] = \"/\") do={:local \
    expd [\$dateint d=\$comment] ; :local expt [\$timeint t=\$gettime] ; :if (\
    (\$expd < \$today and \$expt < \$curtime) or (\$expd < \$today and \$expt \
    > \$curtime) or (\$expd = \$today and \$expt < \$curtime)) do={ [ /ip hots\
    pot user remove \$i ]; [ /ip hotspot active remove [find where user=\$name\
    ] ];}}}" policy=\
    ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon \
    start-date=2026-12-10 start-time=05:15:42
add comment="Monitor Profile MINGGUAN" !days interval=2m59s name=MINGGUAN \
    on-event=":local dateint do={:local montharray ( \"jan\",\"feb\",\"mar\",\
    \"apr\",\"may\",\"jun\",\"jul\",\"aug\",\"sep\",\"oct\",\"nov\",\"dec\" );\
    :local days [ :pick \$d 4 6 ];:local month [ :pick \$d 0 3 ];:local year [\
    \_:pick \$d 7 11 ];:local monthint ([ :find \$montharray \$month]);:local \
    month (\$monthint + 1);:if ( [len \$month] = 1) do={:local zero (\"0\");:r\
    eturn [:tonum (\"\$year\$zero\$month\$days\")];} else={:return [:tonum (\"\
    \$year\$month\$days\")];}}; :local timeint do={ :local hours [ :pick \$t 0\
    \_2 ]; :local minutes [ :pick \$t 3 5 ]; :return (\$hours * 60 + \$minutes\
    ) ; }; :local date [ /system clock get date ]; :local time [ /system clock\
    \_get time ]; :local today [\$dateint d=\$date] ; :local curtime [\$timein\
    t t=\$time] ; :foreach i in [ /ip hotspot user find where profile=\"MINGGU\
    AN\" ] do={ :local comment [ /ip hotspot user get \$i comment]; :local nam\
    e [ /ip hotspot user get \$i name]; :local gettime [:pic \$comment 12 20];\
    \_:if ([:pic \$comment 3] = \"/\" and [:pic \$comment 6] = \"/\") do={:loc\
    al expd [\$dateint d=\$comment] ; :local expt [\$timeint t=\$gettime] ; :i\
    f ((\$expd < \$today and \$expt < \$curtime) or (\$expd < \$today and \$ex\
    pt > \$curtime) or (\$expd = \$today and \$expt < \$curtime)) do={ [ /ip h\
    otspot user remove \$i ]; [ /ip hotspot active remove [find where user=\$n\
    ame] ];}}}" policy=\
    ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon \
    start-date=2026-12-10 start-time=04:41:51
