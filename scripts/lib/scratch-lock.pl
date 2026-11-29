# The shell has no kernel locking primitive. Both modes lock the directory
# inode, including for runs created by older Linux versions of the wrapper.
use strict;
use warnings;
use Errno qw(ENOENT EWOULDBLOCK);
use Fcntl qw(:flock F_SETFD O_RDONLY O_NOFOLLOW);

my ($mode, $dir, @command) = @ARGV;
my $clean = $mode eq 'clean';
sysopen(my $lock, $dir, O_RDONLY | O_NOFOLLOW) or do {
    exit 0 if $clean && $! == ENOENT;
    die "open scratch directory $dir: $!\n";
};
flock($lock, $clean ? LOCK_EX | LOCK_NB : LOCK_EX) or do {
    exit 0 if $clean && $! == EWOULDBLOCK;
    die "lock $dir: $!\n";
};

my @held = stat($lock) or die "stat locked directory $dir: $!\n";
my @path = lstat($dir);
if (!@path) {
    exit 0 if $clean && $! == ENOENT;
    die "stat $dir: $!\n";
}
die "unexpected scratch directory: $dir\n" unless -d _ && $held[0] == $path[0] && $held[1] == $path[1];
exit 0 if $clean && $held[4] != $>;

if ($clean) {
    my $marker = "$dir/.build-scratch-run";
    exit 0 unless -f $marker && !-l $marker;
    @command = ('find', $dir, '-xdev', '-depth', '-delete');
} elsif ($mode eq 'run' && @command) {
    for my $name ('.nobackup', '.build-scratch-run') {
        open(my $marker, '>', "$dir/$name") or die "mark $dir: $!\n";
        close($marker) or die "close $name: $!\n";
    }
} else {
    die "usage: scratch-lock.pl run DIRECTORY COMMAND ... | clean DIRECTORY\n";
}
# Retain the lock in the supervisor and pass it to the process it starts.
fcntl($lock, F_SETFD, 0) or die "inherit scratch lock: $!\n";
my $status = system { $command[0] } @command;
if ($status == -1) {
    my $code = $! == ENOENT ? 127 : 126;
    warn "start $command[0]: $!\n";
    exit $code;
}
exit(128 + ($status & 127)) if $status & 127;
exit($status >> 8) if $status;
die "cleanup left $dir in place\n" if $clean && -e $dir;
