sa-mysql-galera
========

[![Build Status](https://github.com/softasap/sa-mysql-galera/workflows/CI/badge.svg?event=push)](https://github.com/softasap/sa-mysql-galera/actions?query=workflow%3ACI)

mysql-wsrep (Galera Cluster for MySQL, Codership lineage) installer with wsrep clustering support.

This role installs the **Codership mysql-wsrep** server (MySQL with the wsrep
patch) together with the **galera-4** wsrep provider from the official
`releases.galeracluster.com` repositories. It is NOT MariaDB Galera and NOT
Percona XtraDB Cluster - for those use the separate `sa-mariadb` role.

Supported platforms and versions (repos probed live 2026-12-29)
---------------------------------------------------------------

Two mysql-wsrep series are currently published upstream:

| series | status | ubuntu jammy (22.04) | ubuntu noble (24.04) | debian bookworm (12) | el8 | el9 |
|--------|--------|----------------------|----------------------|----------------------|-----|-----|
| 8.4 (LTS, default) | tracks MySQL 8.4 LTS | yes | yes (8.4.6-26.24) | yes | yes | yes |
| 8.0 | tracks MySQL 8.0 (EOL upstream) | yes | yes (8.0.43-26.24) | yes | yes | yes |

Platform drops (documented, evidence-based):

* **Debian 13 (trixie)** - Codership publishes no trixie suite (bookworm is the
  newest debian suite; last repo sync 2025-09-10).
* **Alpine** - Codership ships no musl/alpine builds of mysql-wsrep (alpine's
  `galera` apk package serves MariaDB, not Codership MySQL).
* **Ubuntu 26.04** - no suite published (affects the docker CI scenario, which
  therefore runs ubuntu2404 only).
* **Legacy series 5.5/5.6/5.7** - repositories remain online but the MySQL
  series are long EOL; use the git history (tag 1.1.x) for those.

Upstream health note: Codership was acquired by MariaDB Corporation (2023);
the galera-4 provider source is still actively developed (26.4.29,
2026-11-16), while mysql-wsrep binaries were last synced 2025-09-10 and
8.x source branches are no longer public. The install path is fully
functional and signed; if the upstream repo disappears, this role will
follow the sa-kong wind-down precedent.

Example of usage (all parameters are optional)

Simple

```YAML
  roles:
    - {
        role: "sa-mysql-galera"
      }
```

Advanced:

```YAML
  roles:
    - {
        role: "sa-mysql-galera",
        option_harden_mysql: true,
        mysql_root_user: root,
        mysql_root_password: "Devroot1!",
        mysql_wsrep_release: "8.4",
        mysql_databases:
          - name: app_db
            encoding: utf8mb4
            collation: utf8mb4_general_ci
        mysql_users:
          - name: app_user
            host: "%"
            password: dYud8LHBBptGN96LSn0e
            priv: "app_db.*:ALL"
      }
```

Version selector
----------------

`mysql_wsrep_release: "8.4"` (default) | `"8.0"`. The legacy
`mysql_family: 5.5/5.6/5.7` parameter is gone (series EOL, see matrix above).

Default root password changed `devroot` -> `Devroot1!`: the password must be
option-file safe (no `#` or `;` - they are comment characters in my.cnf) and
satisfy the validate_password MEDIUM policy shipped by 8.x packages.

Galera cluster wiring
---------------------

By default the role produces a **standalone wsrep node** (`wsrep_cluster_address=gcomm://`,
auto-bootstraps on start). For a multi-node cluster pass the member list:

```YAML
  roles:
    - role: "sa-mysql-galera"
      galera_cluster_name: "mysql_cluster"
      galera_cluster_address: "gcomm://10.0.0.11,10.0.0.12,10.0.0.13"
      # on the FIRST node only:
      galera_bootstrap_node: true
```

Cluster knobs (all optional): `galera_sst_method` (default `rsync` - the role
installs rsync for you), `galera_sst_auth` (default `root:<mysql_root_password>`),
`galera_node_address` (defaults to the default interface address),
`galera_node_name` (defaults to inventory hostname), `galera_buffer_pool_size`
(default `256M`), `galera_wsrep_ssl` + `galera_ssl_dir` (optional wsrep SSL for
the provider/SST channel; provision `ca-cert.pem`, `server-cert.pem`,
`server-key.pem` into `galera_ssl_dir` yourself - the molecule scenario shows a
working example under `molecule/default/files/ssl/`).

The role bootstraps the primary component with `galera_new_cluster` on the
`galera_bootstrap_node` when `wsrep_cluster_size` is still 0, and joins the
other nodes (SST from donor) afterwards. SST/bootstrap steps are bounded with
async timeouts so a hung donor fails loudly instead of blocking forever.

Legacy my.cnf patching interface is preserved: `mycnf_base_properties` /
`mycnf_extra_properties` (lists of `{regexp, line, insertafter}` items applied
to the server config file).

Dropped legacy interfaces (documented):

* python2 stack (`python-pip` / `MySQL-python`) - the ansible mysql modules
  now use distro `python3-pymysql` / `python3-PyMySQL`, installed by the role.
* expect-based hardening script (`templates/harden/*`) - replaced by
  idempotent SQL (anonymous users, remote root, test database), same steps.
* `tasks_mysqldb_import_databag.yml` (vagrant `/vagrant/databag` import) -
  vagrant-specific, never referenced by the role task flow.

Molecule test matrix
--------------------

Default (libvirt) scenario exercises a **real 3-node galera cluster** on
ubuntu2404 (series 8.4): verification writes a marker row on node `a` and
reads it back on nodes `b` and `c` (cross-node replication proof), plus
`wsrep_ready ON` and `wsrep_cluster_size == 3`. Standalone single-node wsrep
bootstrap is validated for series 8.0/8.4 on ubuntu2404, debian12 (bookworm)
and rocky9. The docker scenario (CI) runs single-node bootstrap x series 8.0
+ 8.4 on ubuntu2404 containers.

With 8 VMs the default scenario needs a generous runtime bound:
`systemd-run --user --scope --collect -p RuntimeMaxSec=5400s` (see Makefile).

Usage with ansible galaxy workflow
----------------------------------

If you installed the sa-mysql-galera role using the command

```
   ansible-galaxy install softasap.sa-mysql-galera
```

the role will be available in the folder library/softasap.sa-mysql-galera
Please adjust the path accordingly.

```YAML

     - {
         role: "softasap.sa-mysql-galera"
       }

```

requirements.yml snippet:

```YAML
- src: softasap.sa-mysql-galera
  name: sa-mysql-galera
```


Copyright and license
---------------------

Code is dual licensed under the [BSD 3 clause] (https://opensource.org/licenses/BSD-3-Clause) and the [MIT License] (http://opensource.org/licenses/MIT). Choose the one that suits you best.

Reach us:

Subscribe for roles updates at [FB] (https://www.facebook.com/SoftAsap/)

Join gitter discussion channel at [Gitter] (https://gitter.im/softasap)

Discover other roles at  http://www.softasap.com/roles/registry_generated.html

visit our blog at http://www.softasap.com/blog/archive.html
