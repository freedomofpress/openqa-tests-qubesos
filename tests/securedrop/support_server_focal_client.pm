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

    # Diagnostic: which worker host ports answer from this VM (000 = no
    # connection). Each worker instance N runs its os-autoinst command server
    # on port 20003 + N*10. If other instances' ports answer but the server's
    # forwarded port does not, the forward is the problem; if only our own
    # instance answers, worker instances are isolated from each other.
    my $probe = 'for p in $(seq 20013 10 20203) ' . $port . '; do echo "$p $(curl -s -o /dev/null -m 3 -w %{http_code} http://10.0.2.2:$p/)"; done';
    record_info('host ports', 'own instance: ' . get_var('WORKER_INSTANCE') . ", server port: $port\n"
        . script_output($probe, timeout => 120, proceed_on_failure => 1));

    assert_script_run("curl -f http://10.0.2.2:$port/ | grep support-server-ok");
}

sub test_flags {
    return { fatal => 1 };
}

1;
