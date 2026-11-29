die() { printf 'YOLO: %s\n' "$*" >&2; exit 1; }
log() { printf 'YOLO: %s\n' "$*"; }
usage() {
    echo 'Usage: ./install.sh [-r] [--dry-run] [--force] [--stage DIR] [core] [extra] [dev] [touch] [hw-zenbook] [magicPods] [lower-ram-usage]'
    echo 'Core is always included. -r restores files and skips packages. Stage simulates deployment in DIR.'
    echo '--force overwrites locally modified managed files; replaced files are backed up.'
}
