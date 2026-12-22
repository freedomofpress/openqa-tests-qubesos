use base "basetest";
use strict;
use testapi;
use lockapi;
use mmapi;
use serial_terminal;

# Parallel child job on the same Ubuntu focal cloud image as the server: a
# quick stand-in for the Qubes client. It fetches the server's file through
# the worker host (10.0.2.2), at the port forwarded by the server job, which
# is 18 followed by the server's worker ID.

sub run {
    my ($self) = @_;

    # root password is set by cloud-init, wait for it before logging in
    wait_serial('support-server-cloud-init-done', 600) or die "cloud-init did not finish";
    select_root_console();

    mutex_wait('support_server_ready');
    # the server forwards port 18<worker id>, see support-server-scenarios.yaml
    my $port = '18' . get_job_info(get_parents()->[0])->{assigned_worker_id};
    assert_script_run("curl -f http://10.0.2.2:$port/ | grep support-server-ok");
}

sub test_flags {
    return { fatal => 1 };
}

1;
