# frozen_string_literal: true

require 'spec_helper'

describe 'resolver_config on FreeBSD' do
  platform 'freebsd'
  step_into :resolver_config

  recipe do
    resolver_config 'local DNS' do
      nameservers %w(192.0.2.53 2001:db8::53)
      search %w(example.org)
      override_system_configuration false
    end
  end

  it 'uses the native root group and preserves the resolver file mode' do
    is_expected.to create_template('/etc/resolv.conf').with(owner: 'root', group: 'wheel', mode: '0644')
  end

  it 'renders IPv4 and IPv6 nameservers and the search list' do
    is_expected.to render_file('/etc/resolv.conf')
      .with_content(/nameserver 192\.0\.2\.53/)
      .with_content(/nameserver 2001:db8::53/)
      .with_content(/search example\.org/)
  end

  it 'leaves Linux network manager configuration alone' do
    is_expected.not_to create_directory('/etc/NetworkManager/conf.d')
  end
end
