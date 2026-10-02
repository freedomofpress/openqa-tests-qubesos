use base "installedtest";
use strict;
use testapi;
use lockapi;
use mmapi;
use networking;
use serial_terminal;

# Parallel child job: fetch a file from the support server job, reachable on
# the worker host (10.0.2.2) at the port forwarded by the server job, which
# is 18 followed by the server's worker ID.

sub run {
    my ($self) = @_;

    select_root_console();
    mutex_wait('support_server_ready');
    # the server forwards port 18<worker id>, see support-server-scenarios.yaml
    my $port = '18' . get_job_info(get_parents()->[0])->{assigned_worker_id};

    curl_via_netvm;
    assert_script_run("curl -f http://10.0.2.2:$port/ | grep support-server-ok");
}

1;

# vim: set sw=4 et:
