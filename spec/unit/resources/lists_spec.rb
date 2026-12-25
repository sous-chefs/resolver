# frozen_string_literal: true

require 'spec_helper'

describe 'resolver list inputs' do
  step_into :resolver_config
  platform 'ubuntu', '24.04'

  context 'mixed inputs' do
    recipe do
      resolver_config 'fixture' do
        nameservers ' 192.0.2.1, , 2001:db8::53 '
        search [' corp.example ', '', ' test.example']
        sortlist '192.0.2.0/24, 198.51.100.0/24'
        options 'rotate' => true, 'debug' => false, 'ndots' => 0, 'edns0' => nil
      end
    end

    it 'trims nameserver entries and skips blank fields' do
      expect(chef_run).to render_file('/etc/resolv.conf').with_content(/^nameserver 192\.0\.2\.1$\s+^nameserver 2001:db8::53$/)
    end

    it 'trims search arrays and splits comma-separated sort lists' do
      expect(chef_run).to render_file('/etc/resolv.conf')
        .with_content(%r{^sortlist 192\.0\.2\.0/24 198\.51\.100\.0/24$})
        .with_content(/^search corp\.example test\.example$/)
    end

    it 'renders enabled flags without values and skips disabled flags' do
      expect(chef_run).to render_file('/etc/resolv.conf').with_content(/^options rotate ndots:0 edns0$/)
    end
  end

  context 'older glibc' do
    automatic_attributes['languages']['c']['glibc']['version'] = '2.9'
    recipe do
      resolver_config 'legacy' do
        nameservers '192.0.2.1'
        search %w(a b c d e f g)
      end
    end

    it 'compares version components instead of decimal numbers' do
      expect { chef_run }.to raise_error(Chef::Exceptions::ValidationFailed, /limited to 6/)
    end
  end

  context 'macOS without glibc' do
    platform 'mac_os_x', '12'
    recipe do
      resolver_config 'mac' do
        nameservers '192.0.2.1'
        search %w(a b c d e f g)
      end
    end

    it 'does not impose glibc-specific limits' do
      expect(chef_run).to render_file('/etc/resolv.conf').with_content(/^search a b c d e f g$/)
    end
  end
end
