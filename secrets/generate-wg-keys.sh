function listsecrets () {
    nix eval --file ./secrets.nix --json | jq -r "keys | .[]"
}

listsecrets | grep \^isla | while read file 
do
  if [ -f $file ]; then
    echo "Already exists: $file."
  else
    echo "Generating $file"
    SECRET_FILE=$(mktemp)
    wg genkey > $SECRET_FILE
    cat $SECRET_FILE | agenix -e $file
    cat $SECRET_FILE | wg pubkey > "${file/wgpriv.age/"wgpub"}"
    shred -uv $SECRET_FILE
  fi
done
