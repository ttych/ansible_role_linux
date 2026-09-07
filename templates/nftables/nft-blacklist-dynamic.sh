#!/bin/sh

SCRIPT_NAME="${0##*/}"
SCRIPT_RPATH="${0%$SCRIPT_NAME}"
SCRIPT_PATH=`cd "${SCRIPT_RPATH:-.}" && pwd`


NFT_BLACKLIST_DYNAMIC_V4_SET="{{ sys_nftables_blacklist_dynamic_v4_set_name }}"
NFT_BLACKLIST_DYNAMIC_V6_SET="{{ sys_nftables_blacklist_dynamic_v6_set_name }}"

echo2()
{
  echo >&2 "$@"
}

usage()
{
  cat >&2 <<EOF
Usage is: $0 <flush|add|delete> <parameter>

    $0 flush <ipv4|v4|ipv6|v6|all>
    $0 add <ip> <1s|1h|1d|...|never>
    $0 delete <ip>
EOF
}

if [ $# -eq 0 ]; then
  usage
  exit 1
fi


_nft_blacklist_dynamic_flush()
{
  nft flush set inet filter "$1"
}

_nft_blacklist_dynamic_add()
{
  nft add element inet filter "$1" { "$2" ${3:+timeout $3} }
}

_nft_blacklist_dynamic_delete()
{
  nft delete element inet filter "$1" { "$2" }
}

_nft_blacklist_dynamic_list()
{
  echo "$1 content :"
  nft list set inet filter "$1"
}


nft_blacklist_dynamic_add()
{
  case "$1" in
    *:*)
      _nft_blacklist_dynamic_add "$NFT_BLACKLIST_DYNAMIC_V6_SET" "$@"
      ;;
    *.*.*.*)
      _nft_blacklist_dynamic_add "$NFT_BLACKLIST_DYNAMIC_V4_SET" "$@"
      ;;
    *) echo2 "unknow ip \"$1\" format"
       return 1
       ;;
  esac
}

nft_blacklist_dynamic_delete()
{
  case "$1" in
    *:*)
      _nft_blacklist_dynamic_delete "$NFT_BLACKLIST_DYNAMIC_V6_SET" "$@"
      ;;
    *.*.*.*)
      _nft_blacklist_dynamic_delete "$NFT_BLACKLIST_DYNAMIC_V6_SET" "$@"
      ;;
    *) echo2 "unknow ip \"$1\" format"
       return 1
       ;;
  esac
}

nft_blacklist_dynamic_flush()
{
  case "$1" in
    all) _nft_blacklist_dynamic_flush "$NFT_BLACKLIST_DYNAMIC_V4_SET"
         _nft_blacklist_dynamic_flush "$NFT_BLACKLIST_DYNAMIC_V6_SET"
         ;;
    ipv4|v4) _nft_blacklist_dynamic_flush "$NFT_BLACKLIST_DYNAMIC_V4_SET"
             ;;
    ipv6|v6) _nft_blacklist_dynamic_flush "$NFT_BLACKLIST_DYNAMIC_V6_SET"
             ;;
    *) echo2 "unknow flush parameter \"$1\""
       usage
       return 1
       ;;
  esac
}

nft_blacklist_dynamic_list()
{
  case "$1" in
    ""|all) _nft_blacklist_dynamic_list "$NFT_BLACKLIST_DYNAMIC_V4_SET"
            _nft_blacklist_dynamic_list "$NFT_BLACKLIST_DYNAMIC_V6_SET"
            ;;
    ipv4|v4) _nft_blacklist_dynamic_list "$NFT_BLACKLIST_DYNAMIC_V4_SET"
             ;;
    ipv6|v6) _nft_blacklist_dynamic_list "$NFT_BLACKLIST_DYNAMIC_V6_SET"
             ;;
  esac
}


nft_blacklist_dynamic()
{
  case $1 in
    add)
      shift
      nft_blacklist_dynamic_add "$@"
      ;;
    delete)
      shift
      nft_blacklist_dynamic_delete "$@"
      ;;
    flush)
      shift
      nft_blacklist_dynamic_flush "$@"
      ;;
    list)
      shift
      nft_blacklist_dynamic_list "$@"
      ;;
    *)
      echo2 "unknown action \"$1\""
      usage
      return 1
      ;;
  esac
}


case "$SCRIPT_NAME" in
  nft[_-]blacklist[_-]dynamic*)
    nft_blacklist_dynamic "$@"
    ;;
esac
