#
# Be sure to run `pod lib lint MossKit.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MossKit'
  s.version          = '2.0.2'
  s.summary          = 'Reusable Foundation and UIKit utilities for Mosavi applications'

# This description is used to generate tags and improve search results.
#   * Think: What does it do? Why did you write it? What is the focus?
#   * Try to keep it short, snappy and to the point.
#   * Write the description between the DESC delimiters below.
#   * Finally, don't worry about the indent, CocoaPods strips it!

  s.description      = <<-DESC
MossKit provides reusable Foundation helpers, UIKit extensions, lightweight
components, non-sensitive caching, and protocol-based service registration for
Mosavi applications on Apple platforms.
  DESC

  s.homepage         = 'https://github.com/MosaviOrg/MossKit'
  s.license          = { :type => 'AGPL-3.0', :file => 'LICENSE' }
  s.author           = 'Moss Contributors'
  s.source           = { :git => 'https://github.com/MosaviOrg/MossKit.git', :tag => s.version.to_s }

  s.ios.deployment_target = '15.0'
  s.swift_versions = ['5.9']

  s.frameworks = 'UIKit', 'Foundation', 'Security', 'CryptoKit'
  s.source_files = 'iOSMossKit/Classes/**/*'
  s.dependency 'MMKV', '~> 2.4'
end
