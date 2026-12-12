set -x
export MTX_AUTHINTERNALUSERS_0_PASS=testpw
mediamtx /app/mediamtx.yml & sleep 3
A="-u publisher:testpw"
add() { curl -sS $A -w ' [%{http_code}]\n' -X POST http://127.0.0.1:9997/v3/config/paths/add/$1 -d "$2"; }
C='"alwaysAvailable":true,"alwaysAvailableFile":"/app/web/card.mp4"'
add pub "{\"source\":\"publisher\",\"sourceOnDemand\":false,\"maxReaders\":0,$C}"
add pull "{\"source\":\"rtsp://127.0.0.1:8554/live\",\"sourceOnDemand\":false,$C}"
add demand "{\"source\":\"rtsp://127.0.0.1:8554/live\",\"sourceOnDemand\":true,$C}"
sleep 3
curl -sS $A http://127.0.0.1:9997/v3/paths/list; echo
curl -sSL -c /tmp/c -b /tmp/c http://127.0.0.1:8888/live/index.m3u8
timeout 20 ffmpeg -nostdin -loglevel warning -re -stream_loop -1 -i /app/web/card.mp4 -c copy -f flv "rtmp://127.0.0.1:1935/live?user=publisher&pass=testpw" & sleep 10
curl -sS $A http://127.0.0.1:9997/v3/paths/get/live; echo
