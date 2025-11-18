#!/usr/bin/env sh
# load fn from lib
. ./gen_lib.sh

#encode str2hex
#~ printf "Hello" | od -A n -t x1
#~ printf "Hello" | hexdump -v -e '/1 "%02X "'
#decode hex2str
#~ printf "48 65 6C 6C 6F" | xxd -r -p

# for ID
# base encode dec2hex
#~ printf "684b159e5a85d4a021dd0b1c"|xxd -p
# base decode hex2dec
#~ printf "3638346231353965356138356434613032316464306231630a"|xxd -r -p

# header
#id,walletId,type,credit,debit,fee,currency,timestamp,pendingConfirmation,journalId,lnMemo,usd,feeUsd,recipientWalletId,username,memoFromPayer,paymentHash,pubkey,feeKnownInAdvance,address,txHash,displayAmount,displayFee,displayCurrency
# oder
#DESC

walletID=$(uuid)
types="on_us invoice payment ln_on_us fee_reimbursement "
startID="363361383136613338323766633561666336356363313431"

idD="$startID"
# while 1; do 

idD=$( printf "${idD} + ( ${RANDOM} / 2 )\n"|bc ) ; idX=$( printf "${idD}a" | xxd -r -p) ; echo $idX
credit=""
debit=""
fee=""
currency=""
timestamp="Thu Jun 12 2025 17:59:58 GMT+0000 (Coordinated Universal Time)"
journalId=$() # first 8 bytes (16 encoded caracters) of idX
# done
