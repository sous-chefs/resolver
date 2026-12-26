# frozen_string_literal: true

require 'pathname'

module Resolver
  module Cookbook
    module Helpers
      RESOLVER_RESOLV_CONF_DEFAULT = '/etc/resolv.conf'
      RESOLVER_RESOLVED_CONF_DEFAULT = '/etc/systemd/resolved.conf'
      RESOLVER_CONF_USER_DEFAULT = 'root'

      def resolver_list(value)
        entries = value.is_a?(String) ? value.split(',') : value
        entries.map { |entry| entry.to_s.strip }.reject(&:empty?)
      end

      def resolver_search_list(value)
        list = resolver_list(value)
        return list unless legacy_glibc?

        raise Chef::Exceptions::ValidationFailed, 'Search domains are limited to 6 with glibc < 2.26' if list.size > 6
        raise Chef::Exceptions::ValidationFailed, 'Search list is limited to 256 characters with glibc < 2.26' if list.join(' ').length > 256

        list
      end

      def legacy_glibc?
        version = node.dig('languages', 'c', 'glibc', 'version').to_s[/\A\d+(?:\.\d+)*/]
        version && Gem::Version.new(version) < Gem::Version.new('2.26')
      end

      def resolver_conf_group_default
        node['root_group']
      end

      def resolver_override_default(file)
        return false if Pathname.new(file).mountpoint?

        true
      end
    end
  end
end
