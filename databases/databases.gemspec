# databases.gemspec
Gem::Specification.new do |spec|
  spec.name          = "databases"
  spec.version       = "0.1.0"
  spec.authors       = ["Your Name"]
  spec.email         = ["your.email@example.com"]

  spec.summary       = "Multi-database adapter for student management"
  spec.description   = "A unified interface for MySQL, PostgreSQL and Oracle databases"
  spec.homepage      = "https://github.com/yourusername/databases"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7.0"

  # Specify which files should be added to the gem
  spec.files         = Dir['lib/**/*.rb'] + Dir['config/**/*'] + Dir['migrations/**/*'] + Dir['seeds/**/*'] + ['README.md']
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["databases"]

  # Runtime dependencies
  spec.add_runtime_dependency "mysql2", "~> 0.5"
  spec.add_runtime_dependency "pg", "~> 1.4"
  spec.add_runtime_dependency "oci8", "~> 2.2"
end