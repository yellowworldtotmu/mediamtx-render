export MTX_AUTHINTERNALUSERS_0_PASS=testpw
mediamtx /app/mediamtx.yml & sleep 3
A="-u publisher:testpw"; U=http://127.0.0.1:9997/v3
req() { curl -sS $A -w " RESULT $1 $2 [%{http_code}]\n" -X $1 $U/config/paths/$2 -d "$3"; }
on='"alwaysAvailable":true,"alwaysAvailableFile":"/app/web/card.mp4"'
off='"alwaysAvailable":false,"alwaysAvailableFile":""'
req POST add/a "{\"source\":\"publisher\",\"sourceOnDemand\":false,$on}"
req PATCH patch/a "{\"source\":\"rtsp://127.0.0.1:8554/live\",\"sourceOnDemand\":true,$off}"
req PATCH patch/a "{\"source\":\"publisher\",\"sourceOnDemand\":false,$on}"
req POST add/b "{\"source\":\"publisher\",\"sourceOnDemand\":false,$off}"
timeout 15 ffmpeg -nostdin -loglevel warning -re -stream_loop -1 -i /app/web/card.mp4 -c copy -f flv "rtmp://127.0.0.1:1935/live?user=publisher&pass=testpw" & sleep 8
curl -sS $A $U/paths/get/live; echo " RESULT live"
