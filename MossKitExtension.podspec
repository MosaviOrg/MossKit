Pod::Spec.new do |s|
  s.name             = 'MossKitExtension'
  s.version          = '2.0.2'
  s.summary          = 'App-extension-safe utilities for Mosavi applications'
  s.description      = <<-DESC
MossKitExtension provides the extension-safe subset of MossKit without MMKV
or APIs that require UIApplication.shared.
  DESC

  s.homepage         = 'https://github.com/MosaviOrg/MossKit'
  s.license          = { :type => 'AGPL-3.0', :file => 'LICENSE' }
  s.author           = 'Moss Contributors'
  s.source           = { :git => 'https://github.com/MosaviOrg/MossKit.git', :tag => s.version.to_s }

  s.ios.deployment_target = '15.0'
  s.swift_versions = ['5.9']

  s.frameworks = 'UIKit', 'Foundation', 'Security', 'CryptoKit'
  s.source_files = [
    'iOSMossKit/Classes/Foundation/**/*',
    'iOSMossKit/Classes/Security/**/*',
    'iOSMossKit/Classes/ServiceCenter/**/*',
    'iOSMossKit/Classes/UIKit/**/*',
    'iOSMossKit/Classes/Exports.swift'
  ]
  s.exclude_files = [
    'iOSMossKit/Classes/Foundation/Category/OC/NSObject+Additions.h',
    'iOSMossKit/Classes/Foundation/Category/OC/NSObject+Additions.m',
    'iOSMossKit/Classes/UIKit/Category/UIApplication+Additions.swift',
    'iOSMossKit/Classes/UIKit/Category/UIWindow+Additions.swift',
    'iOSMossKit/Classes/UIKit/Category/UIView+HitTestEdgeInsets.swift',
    'iOSMossKit/Classes/UIKit/Category/OC/MSKeyboardAvoidance.h',
    'iOSMossKit/Classes/UIKit/Category/OC/MSKeyboardAvoidance.m',
    'iOSMossKit/Classes/UIKit/Category/OC/UIView+Additions.h',
    'iOSMossKit/Classes/UIKit/Category/OC/UIView+Additions.m',
    'iOSMossKit/Classes/UIKit/Responder.swift',
    'iOSMossKit/Classes/UIKit/UIKitTool.swift'
  ]
end
