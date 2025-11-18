#!/usr/bin/env sh

# todo:
# gen ln invoice, currently just random hex num
# gen addresses from key material, currently external input

# this is for simulating stacking sats by buying and transferring to self custodial wallet
# maybe there is some more to the wallet you can create in coinfinity

# header
#"Order ID",Type,Date,"Amount EUR","Amount Crypto",Crypto,Price,"Fee %",Address,Transaction,"LN Invoice","Transaction type"

# sortby
#DESC

# types, possible as confirmed by customer service
#~ types="buy sell"
#~ txTypes="Onchain Lightning"
#~ fees="1.18 0.99 0.78 0.00" # seen examples, sorted: normal, with temp. rebate for savings plan campaign, with temp. rebate for ref code, with rebate for registered devs

# ID, example "PFBC-22CC-AB+1"
# first 4 chars shows order type "PF" for savings plan or "BF" for buy order as well as crypto, always "BC"
# last number with leadin "+" is consecutives for executions of the same savings plan only, no "+" or suffix for single orders, option base 1
#~ orderID=""
#~ type="" # one of types, input
#~ date="\""$(date -d"@"$(( "${timestamp}" + "${RANDOM}" / 2 )) +"%Y-%m-%d %H:%M:%S")"\"" # 2025-08-25 10:41:11, input
#~ amountEUR="100.00" # input or calc based on price
#~ amountCRY="" # input or calc based on price
#~ crypto="BTC" # static, bitcoin-only was not the solid plan (:?
#~ price="" # may be fetched from a separate csv and still need to be corrected by feeP as this is the price after fee
#~ feeP="" # one of fees
#~ address="" # e.g. onchain addr "bc1q…", ln address "user@example.com", maybe lnurl etc.
#~ tx="" # txid "", empty when ln
#~ invoice="" # ln invoice "lnbc…", empty when txType=Onchain
#~ txType="" # one of txTypes

# source collected fn
. ./gen_lib.sh

# header
header="\"Order ID\",Type,Date,\"Amount EUR\",\"Amount Crypto\",Crypto,Price,\"Fee %\",Address,Transaction,\"LN Invoice\",\"Transaction type\""
sortby="DESC"

# config
startStamp="1711920000"   # 2024-12-01 00:00:00
step=$((60*60*24*7))      # 1 week
timestamp=$startStamp

types="buy sell"
txTypes="Onchain Lightning"
fees="1.18 0.99 0.78 0.00"
crypto="BTC"

# addresses/examples
onchainAddr="bc1qdlrtvcgpxrwxnwxz8zg9hfdk4vcqlxpxyldqfj"
lnAddr="user@example.com"

# number of orders to generate
nOrders=10
stack=""

# genTx "$timestamp" "Onchain" "buy" $(echo "$fees" | awk 'NR==1 {print $1}') "100.00" ""
genTxStr() {
    test "$#" -lt "6" && { printf "%s\n" "argument(s) missing: '$@'"; return 1; }
    timestamp="$1"; shift;
    case "$1" in
      "Onchain") txType="$1";;
      "Lightning") txType="$1";;
      *) printf "%s\n" "error: wrong txType: '$1'"; return 1;;
    esac
    case "$2" in
      "buy") type="$2";;
      "sell") type="$2";;
      *) printf "%s\n" "error: wrong type: '$2'"; return 1;;
    esac
    feeP="$3";
    case "$5" in
      "order") order="$5";;
      "plan") order="$5";;
      *) printf "%s\n" "error: wrong order type: '$5'"; return 1;;
    esac
    i="$6"

	# price without fee
	
	year=$(date -d"@$timestamp" +"%Y")
	latestfile=$(ls -l -n prices/*.csv|tail -1|grep -o "prices/.*"|cut -d"/" -f2|cut -d"_" -f1)
	if test "$year" -le "$latestfile"; then
		price=$(getPrice "$timestamp" "prices/${year}_investing-com_btc-eur.csv")
	else # recent data
		price=$(getPrice "$timestamp" "prices_btceur_investing-com.csv")
	fi
	# correct price by fee
	price="scale=6;x=$price * ( 1 - $feeP / 100 ); if(x<1) print 0; x" | bc
	
	# buy btc
	if test "$type" = "buy"; then
		amountEUR=$(echo "scale=2;x=$4 / 1; if(x<1) print 0; x"|bc)
		# calculate amount crypto = EUR / price, 8 decimals
		amountCRY=$(awk -v eur="$amountEUR" -v p="$price" 'BEGIN{printf "%.8f", eur/p}')
	# sell btc
 	else
		amountCRY=$(echo "scale=8;x=$4 / 1; if(x<1) print 0; x"|bc)
		amountEUR=$(awk -v cry="$amountCRY" -v p="$price" 'BEGIN{printf "%.2f", cry*p}')
    fi
    dateStr="\""$(date -d"@"$(( ${timestamp} + RANDOM / 2 )) +"%Y-%m-%d %H:%M:%S")"\""

    # transaction info
    if [ "$txType" = "Onchain" ]; then
        address="$onchainAddr"
        tx=$(random_txid)
        invoice=""
    else
        address="$lnAddr"
        tx=""
        # todo: properly encoded bolt 11 invoice, not the mere stud from random
        invoice="lnbc"$( generate_random 0 15 "x" $(echo -n $(generate_random 2 4 "s" 1)|tr -d '\n')$(echo -n $(generate_random 0 9 "s" 2)|tr -d '\n'|tr -d " ") )
    fi

    # order ID

    if test "$order" = "plan" ; then
      prefix="PFBC-"$( generate_random 0 15 "x" 4 "U" )"-"$( generate_random 0 15 "x" 2 "U" )
      orderID="${prefix}+${i}"
    else
      prefix="BF"
      test "$txType" = "Onchain" && {
        orderID="${prefix}BC-"$( generate_random 0 15 "x" 4 "U" )"-"$( generate_random 0 15 "x" 2 "U" )
      } || {
        orderID="${prefix}LN-"$( generate_random 0 15 "x" 4 "U" )"-"$( generate_random 0 15 "x" 2 "U" )
      }
    fi

    # build entry
    entry="${orderID},${type},${dateStr},${amountEUR},${amountCRY},${crypto},${price},${feeP},${address},${tx},${invoice},${txType}"
    printf "$entry"
}

startStamp="1711920000"
step=$((60*60*24*7))      # 1 week

timestamp="$startStamp"

# OC single buy
onchainAddr="bc1qnnmcz4ztl4jlrcltzqxj5g4lhk0wcc9jqwruk9"
entry=$(genTxStr $(( "$timestamp" - ( 60 * 60 * 24 * 366 ) )) "Onchain" "buy" $(echo "$fees" | awk 'NR==1 {print $3}') "10000.00" "order")
stack="${entry}"$'\n'"${stack}"

# LN buy
timestamp=$(( "$timestamp" + "$step" ))
lnAddr="user@example.com"
entry=$(genTxStr "$timestamp" "Lightning" "buy" $(echo "$fees" | awk 'NR==1 {print $2}') "100.00" "order")
stack="${entry}"$'\n'"${stack}"

# OC single buy
timestamp=$(( "$timestamp" + "$step" ))
onchainAddr="bc1qnnmcz4ztl4jlrcltzqxj5g4lhk0wcc9jqwruk9"
entry=$(genTxStr "$timestamp" "Onchain" "buy" $(echo "$fees" | awk 'NR==1 {print $2}') "200.00" "order")
stack="${entry}"$'\n'"${stack}"

# OC saving plan buy
onchainAddr="bc1qdlrtvcgpxrwxnwxz8zg9hfdk4vcqlxpxyldqfj"
for i in $(seq 1 $nOrders); do
    timestamp=$(( "$timestamp" + "$step" ))

    entry=$(genTxStr "$timestamp" "Onchain" "buy" $(echo "$fees" | awk 'NR==1 {print $1}') "100.00" "plan" "$i")

    if [ "$sortby" = "DESC" ]; then
        stack="${entry}"$'\n'"${stack}"
    else
        stack="${stack}"$'\n'"${entry}"
    fi
done

# OC single sell
onchainAddr="bc1qnnmcz4ztl4jlrcltzqxj5g4lhk0wcc9jqwruk9"
entry=$(genTxStr $(( "$timestamp" - ( 60 * 60 * 24 ) )) "Onchain" "sell" $(echo "$fees" | awk 'NR==1 {print $1}') "0.35129000" "order")
stack="${entry}"$'\n'"${stack}"

# OC single sell
timestamp=$(( "$timestamp" + "$step" ))
onchainAddr="bc1qnyhdnusxdcugx4xmaf95pyf5hs5wdpzh3ca4pq"
entry=$(genTxStr "$timestamp" "Onchain" "sell" $(echo "$fees" | awk 'NR==1 {print $1}') "0.02" "order")
stack="${entry}"$'\n'"${stack}"

# output
fn=$(date -u -d "@$timestamp" +"%Y-%m-%d")"_gen_coinfinity.csv"
# printf interprets \n
printf "%s\n%s" "$header" "$stack" > "$fn"

# no newline (nor null byte) at EOF
while :
do
	length=$(wc -c <"$fn")
	lastchar=$(tail -c1 "$fn")
#~ echo "lastchar: $lastchar"
	if [ "$length" -ne 0 ] && [ -z "$lastchar" ]; then
		# remove last byte
		#~ dd if="$fn" of="/tmp/file.tmp" bs=1 count=$(($(wc -c < "$fn")-1)) 2>/dev/null
		#~ mv "/tmp/file.tmp" "$fn"
		dd if=/dev/null of="$fn" obs="$((length-1))" seek=1 2>/dev/null
	else
		break
	fi
done

echo "CSV generated: $fn"
#~ echo "lastchar: $lastchar"
