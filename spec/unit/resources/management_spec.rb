# frozen_string_literal: true

require 'spec_helper'

describe 'resolver file management' do
  step_into :resolver_config
  platform 'ubuntu', '24.04'

  context 'a private resolver file' do
    recipe do
      resolver_config 'fixture' do
        config_file '/opt/app/resolv.conf'
        nameservers '192.0.2.53'
        manage_directory true
        backup false
      end
    end

    it 'creates missing directories and respects disabled backups' do
      expect(chef_run).to create_directory('/opt/app').with(recursive: true)
      expect(chef_run).to create_template('/opt/app/resolv.conf').with(backup: false)
    end

    it 'does not disable system DNS for a custom path' do
      expect(chef_run).not_to create_directory('/etc/NetworkManager/conf.d')
    end
  end

  context 'overriding the system file' do
    recipe do
      resolver_config 'system' do
        nameservers '192.0.2.53'
        override_system_configuration true
      end
    end

    it 'keeps the Linux override by default' do
      expect(chef_run).to create_directory('/etc/NetworkManager/conf.d')
      expect(chef_run).not_to create_directory('/etc')
    end

    context 'on macOS' do
      platform 'mac_os_x', '12'
      it 'leaves NetworkManager paths untouched' do
        expect(chef_run).not_to create_directory('/etc/NetworkManager/conf.d')
        expect(chef_run).not_to create_template('/etc/NetworkManager/conf.d/90-dns-none.conf')
      end
    end
  end

  context 'with NetworkManager managed elsewhere' do
    recipe do
      resolver_config 'system' do
        nameservers '192.0.2.53'
        override_system_configuration true
        manage_network_manager false
        backup 3
      end
    end

    it 'controls symlinks independently from NetworkManager' do
      expect(chef_run).not_to create_directory('/etc/NetworkManager/conf.d')
      expect(chef_run).to create_template('/etc/resolv.conf').with(force_unlink: true, backup: 3)
    end
  end
end
