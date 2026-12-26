# resolver_config

[Back to resource list](../README.md#resources)

Introduced: v3.0.0

## Actions

- `:set`

## Properties

| Name                            | Type           | Default                                              | Description                                                                                        |
| ------------------------------- | -------------- | ---------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `config_file`                   | String         | `/etc/resolv.conf`                                   | The path to the resolver configuration file on disk                                                |
| `cookbook`                      | String         | `resolver`                                           | Cookbook to source configuration file template from                                                |
| `template`                      | String         | `resolv.conf.erb`                                    | Template to use to generate the configuration file                                                 |
| `owner`                         | String         | Platform dependant                                   | Owner of the generated configuration file                                                          |
| `group`                         | String         | Platform dependant                                   | Group of the generated configuration file                                                          |
| `mode`                          | String         | `'0644'`                                             | Filemode of the generated configuration file                                                       |
| `nameservers`                   | String, Array  | `nil`                                                | The DNS servers to configure for system name resolution                                            |
| `domain`                        | String         | `nil`                                                | The DNS domain name for the host                                                                   |
| `search`                        | String, Array  | `nil`                                                | The DNS domain search list for the host                                                            |
| `sortlist`                      | String, Array  | `nil`                                                | The DNS sort list for the host                                                                     |
| `options`                       | Hash           | `nil`                                                | Additional options to add to the resolver configuration file                                       |
| `atomic_update`                 | true, false    | `true`                                               | Use atomic replacement for the resolver file.                                                      |
| `override_system_configuration` | true, false    | false on mount points, otherwise true                | Control how Chef handles an existing resolver symlink.                                             |
| `manage_network_manager`        | true, false    | true only for the default path with override enabled | Write the NetworkManager DNS override on Linux. Disabling this leaves existing overrides in place. |
| `manage_directory`              | true, false    | `false`                                              | Create missing parent directories for the resolver file.                                           |
| `backup`                        | Integer, false | Chef template default                                | Number of resolver file backups to keep, or false to disable backups.                              |

Nameservers, search domains and sort lists accept arrays or comma-separated strings. The resource trims surrounding whitespace and drops blank entries without changing order. The six-domain and 256-character checks apply when the detected glibc version is older than 2.26.

For `options`, use `true` or `nil` for a bare flag and `false` to omit it. Numeric values, including zero, render as `name:value`.

## Examples

```ruby
resolver_config '/etc/resolv.conf' do
  nameservers ['1.1.1.1', '1.0.0.1']
  domain 'test.com'
  search ['test1.com', 'test2.com']
  options(
    'timeout' => 2
  )
end
```

A custom resolver path leaves NetworkManager alone by default. On Linux, set `manage_network_manager true` to retain the previous behaviour for custom paths.

```ruby
resolver_config 'application' do
  config_file '/opt/app/resolv.conf'
  nameservers '192.0.2.53'
  manage_directory true
  backup 2
end
```
