#!/bin/sh
 
pid=`pgrep wf-recorder`
status=$?

if [ $status != 0]
then
      pkill --signal SIGINT wf-recorder;
else
    wf-recorder -f ~/media/Screen-Records/$(date +'%Y%m%d_%H%M%S').mkv -p color_range=3 -r 60 &
fi;
