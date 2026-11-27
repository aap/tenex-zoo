#!/bin/sh
# Bring up the network in one tmux session "arpanet": IMP 49 with System C,
# IMP 2 with SRI-AI, and the line between the IMPs (windows imp49, imp2,
# system-c, sri-ai).  The systems must be installed (run.sh install); one
# that is not is left out.  Control-B n goes to the next window, control-B d
# detaches.  SRI-AI has no clock and asks for date and time in its window.
#   arpanet.sh stop    shuts everything down: in each system's window it logs
#       in as OPERATOR (if nobody is), halts TENEX (QUIT, H, .) and leaves the
#       simulator, then stops the IMPs.  It types into the consoles, so leave
#       them alone meanwhile; a console that is inside a TELNET connection or
#       a program it cannot leave with control-C must be stopped by hand.
cd "$(dirname "$0")/.." || exit 1
S=arpanet
if [ "$1" = stop ]; then
    tmux has-session -t $S 2>/dev/null || { echo "no tmux session '$S'"; exit 1; }
    k() { tmux send-keys -t "$S:$W" "$@"; }
    last() { tmux capture-pane -p -t "$S:$W" | grep -v '^$' | tail -1; }
    for W in system-c sri-ai; do
        tmux list-windows -t $S -F '#W' | grep -qx $W || continue
        tmux capture-pane -p -t "$S:$W" | grep -q "$W stopped" && continue
        echo "halting $W"
        k C-c; sleep 4
        k 'login operator operator 1' Enter; sleep 7
        k 'enable operator' Enter; sleep 3
        k 'quit' Enter; sleep 5
        k h; sleep 2; k .; sleep 12
        # the first control-backslash may only end the start-up script
        k "C-\\"; sleep 2
        last | grep -q '^sim>' || { k "C-\\"; sleep 2; }
        last | grep -q '^sim>' || { echo "  $W did not stop: finish by hand"; continue; }
        tmux capture-pane -p -t "$S:$W" | grep -q 'HALT TENEX' || echo "  $W: no HALT TENEX seen, its disk may not be up to date"
        k q Enter; sleep 2; k Enter
    done
    for W in imp49 imp2; do
        tmux list-windows -t $S -F '#W' | grep -qx $W || continue
        echo "stopping $W"; k C-e; sleep 1; k q Enter; sleep 1; k Enter
    done
    sleep 2; tmux kill-session -t $S 2>/dev/null
    exit 0
fi
tmux has-session -t $S 2>/dev/null && exec tmux attach -t $S
[ -x ext/open-simh/BIN/h316 ] || { echo "IMP simulator not built: run ./setup.sh"; exit 1; }
n=0
for W in system-c sri-ai; do
    [ -e $W/media/installed-mon ] || { echo "$W is not installed: left out"; continue; }
    case $W in system-c) I=49;; sri-ai) I=2;; esac
    if [ $n = 0 ]; then tmux new-session -d -s $S -n imp$I "net/imp.sh $I; echo; echo 'IMP $I stopped'; read x"
    else tmux new-window -t $S -n imp$I "net/imp.sh $I; echo; echo 'IMP $I stopped'; read x"; fi
    tmux new-window -t $S -n $W "$W/run.sh net; echo; echo '$W stopped'; read x"
    n=$((n+1))
done
[ $n = 0 ] && { echo "nothing to start"; exit 1; }
exec tmux attach -t $S
