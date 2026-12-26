# Append a policy only to the two internal userdata entries. Never enable
# formattable or put a metadata encryption key on the temporary /metadata.
\@^/dev/block/bootdevice/by-name/userdata[[:space:]][[:space:]]*/data[[:space:]]@ {
    /fileencryption=/!s/$/,fileencryption=aes-256-xts:aes-256-cts:v1/
}
