#!/usr/bin/env sh

generate_random() {
    #~ set -x
  o="";
  # random number between min and max
  test "$#" -ge "2" && { min=$1; max=$2; }
  local range=$(( max - min + 1))
  p=0
  test "$3" = "x" && { f='%x'; } || {  f="%s "; }
  test "$4" -gt "0" && { g="$4"; } || g=0
  while test "$p" -lt "$g"; do
    p=$(( $p + 1 ))
    o="$o"$(printf "$f" $(( RANDOM % range + min )) )
    #~ printf "$f" $(( RANDOM % range + min ))
  done
  test "$5" = "U" && { o=$( printf "$o"|tr "[:lower:]" "[:upper:]"); }
  printf "%s\n" "$o"
    #~ set +x
}

random_txid() {
  # 64 random hex numbers
  printf "%x" $(generate_random 0 15 "s" 64)
}

# price data: simple simulation
getPrice() {
	# lookup prices
	t="$1"
	test -e "$2" && f="$2" || f="btc_prices.csv"
	test "$#" -ge "3" && float="$3" || float="6" # default for coinfinity
    d=$(date -d"@$t" +"%Y-%m-%d")
    p=$(awk -F'|' -v date="$d" '$1==date {print $2}' $f)
    test -z "$p" && p=$((70000 + RANDOM % 30001))    # if 0 simulate BTC price 70k–100k
	# fill up missing digits
    decimals=$(echo $p|cut -d"." -f2)
    fill=""
    if test "$float" -gt "${#decimals}"; then
		missing=$(( "$float" - "${#decimals}" ))
		fill=$(generate_random 0 4 "s" 1)
		test $(( $missing - 1 )) -gt 0 && fill="$fill"$(generate_random 0 9 "s" $(( $missing - 1 )))
	fi
    printf "$p$fill"|tr -d " "
}

# txid generator
genTxID() {
    # random 64 hex chars
    hexdump -n32 -e'/1 "%02x"' /dev/urandom 2>/dev/null
}

