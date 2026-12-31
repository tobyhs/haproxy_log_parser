Gem::Specification.new do |s|
  s.name = 'haproxy_log_parser'
  s.version = IO.read('VERSION').chomp
  s.authors = ['Toby Hsieh']
  s.homepage = 'https://github.com/tobyhs/haproxy_log_parser'
  s.summary = 'Parser for HAProxy logs in the HTTP log format'
  s.description = s.summary
  s.license = 'MIT'
  s.required_ruby_version = '>= 3.3.0'

  s.add_dependency 'treetop', '~> 1.6'

  s.add_development_dependency 'irb', '~> 1.19'
  s.add_development_dependency 'rake', '~> 13.3'
  s.add_development_dependency 'rspec', '~> 3.13.2'
  s.add_development_dependency 'yard', '~> 0.9.47'

  s.files = `git ls-files`.split($/)
  s.test_files = s.files.grep(%r{\Aspec/})
end
