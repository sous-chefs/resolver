# frozen_string_literal: true

#
# Cookbook:: resolver
# Resource:: config
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

unified_mode true
provides :resolver_config

include Resolver::Cookbook::Helpers

property :config_file, String,
          default: lazy { RESOLVER_RESOLV_CONF_DEFAULT },
          description: 'The path to the resolver configuration file on disk'

property :cookbook, String,
          default: 'resolver',
          description: 'Template source cookbook'

property :template, String,
          default: 'resolv.conf.erb',
          description: 'Template source file'

property :owner, String,
          default: lazy { RESOLVER_CONF_USER_DEFAULT },
          description: 'Generated file owner'

property :group, String,
          default: lazy { resolver_conf_group_default },
          description: 'Generated file group'

property :mode, String,
          default: '0644',
          description: 'Generated file mode'

property :nameservers, [String, Array],
          coerce: proc { |p| resolver_list(p) },
          required: true,
          description: 'The DNS servers to configure for system name resolution'

property :domain, String,
          description: 'The DNS domain name for the host'

property :search, [String, Array],
          coerce: proc { |p| resolver_search_list(p) },
          description: 'The DNS domain search list for the host'

property :sortlist, [String, Array],
          coerce: proc { |p| resolver_list(p) },
          description: 'The DNS sort list for the host'

property :options, Hash,
          description: 'Additional options to add to the resolver configuration file'

property :atomic_update, [true, false],
          default: true,
          description: 'Perform atomic file updates on a per-resource basis'

property :override_system_configuration, [true, false],
          default: lazy { resolver_override_default(config_file) },
          description: 'Override the system DNS configuration, for use with NetworkManager/resolvconf/systemd-resolved'

property :manage_network_manager, [true, false],
          default: lazy { config_file == RESOLVER_RESOLV_CONF_DEFAULT && override_system_configuration },
          description: 'Manage the NetworkManager DNS override on Linux'

property :manage_directory, [true, false],
          default: false,
          description: 'Create missing resolver parent directories'

property :backup, [Integer, false],
          callbacks: { 'must be non-negative or false' => ->(value) { value == false || value >= 0 } },
          description: 'Number of resolver file backups to retain'

action :set do
  if node['os'] == 'linux' && new_resource.manage_network_manager
    directory '/etc/NetworkManager/conf.d' do
      recursive true
    end

    template '/etc/NetworkManager/conf.d/90-dns-none.conf' do
      cookbook new_resource.cookbook
      source '90-dns-none.conf.erb'

      owner new_resource.owner
      group new_resource.group
      mode new_resource.mode

      action :create
    end if ::Dir.exist?('/etc/NetworkManager')
  end

  if new_resource.manage_directory
    directory ::File.dirname(new_resource.config_file) do
      recursive true
    end
  end

  template new_resource.config_file do
    cookbook new_resource.cookbook
    source new_resource.template

    owner new_resource.owner
    group new_resource.group
    mode new_resource.mode

    force_unlink new_resource.override_system_configuration
    manage_symlink_source !new_resource.override_system_configuration

    atomic_update new_resource.atomic_update
    backup new_resource.backup unless new_resource.backup.nil?

    variables(
      nameservers: new_resource.nameservers,
      domain: new_resource.domain,
      search: new_resource.search,
      sortlist: new_resource.sortlist,
      options: new_resource.options
    )
    helpers(Resolver::Cookbook::TemplateHelpers)

    action :create
  end
end
