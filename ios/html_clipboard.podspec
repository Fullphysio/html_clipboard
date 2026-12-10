Pod::Spec.new do |s|
  s.name             = 'html_clipboard'
  s.version          = '0.1.0'
  s.summary          = 'Write text/html and text/plain to the clipboard in one call.'
  s.description      = 'Flutter plugin that puts HTML and plain text on the system clipboard together.'
  s.homepage         = 'https://github.com/Fullphysio/html_clipboard'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'Fullphysio' => 'contact@fullphysio.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'html_clipboard/Sources/html_clipboard/**/*.swift'
  s.dependency 'Flutter'
  s.platform         = :ios, '13.0'
  s.swift_version    = '5.0'
end
