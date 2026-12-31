import os

import testinfra.utils.ansible_runner

testinfra_hosts = testinfra.utils.ansible_runner.AnsibleRunner(
    os.environ['MOLECULE_INVENTORY_FILE']).get_hosts('all')


def test_hosts_file(host):
    f = host.file('/etc/hosts')

    assert f.exists
    assert f.user == 'root'
    assert f.group == 'root'


def test_mysqld_binary(host):
    mysqld = host.run('/usr/sbin/mysqld --version')
    assert mysqld.rc == 0
    assert 'wsrep' in mysqld.stdout.lower() or 'mysql' in mysqld.stdout.lower()
