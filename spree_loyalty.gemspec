# encoding: UTF-8
lib = File.expand_path('../lib/', __FILE__)
$LOAD_PATH.unshift lib unless $LOAD_PATH.include?(lib)

require 'spree_loyalty/version'

Gem::Specification.new do |s|
  s.platform    = Gem::Platform::RUBY
  s.name        = 'spree_loyalty'
  s.version     = SpreeLoyalty::VERSION
  s.summary     = 'Spree Commerce Points-Based Loyalty Program'
  s.description = 'A POS-agnostic points loyalty program for Spree Commerce: customers earn points ' \
                   'on completed orders and redeem them for real Spree::StoreCredit, spendable through ' \
                   'the store\'s existing Store Credit payment method — no new checkout code needed. ' \
                   'Independent of any point-of-sale or payment provider.'
  s.required_ruby_version = '>= 3.2'

  s.author    = 'Amit Solanki'
  s.email     = 'amitkssolanki@gmail.com'
  s.homepage  = 'https://github.com/amitkssolanki/spree_loyalty'
  s.license   = 'MIT'

  s.metadata = {
    'homepage_uri' => s.homepage,
    'source_code_uri' => s.homepage,
    'changelog_uri' => "#{s.homepage}/blob/main/CHANGELOG.md",
    'bug_tracker_uri' => "#{s.homepage}/issues"
  }

  s.files = `git ls-files -z`.split("\x0").reject do |f|
    f.start_with?('spec/') && !f.start_with?('spec/fixtures')
  end
  s.require_path = 'lib'
  s.requirements << 'none'

  spree_version = '>= 5.4.0.beta'
  s.add_dependency 'spree', spree_version
  s.add_dependency 'spree_admin', spree_version

  s.add_development_dependency 'spree_dev_tools'
  s.add_development_dependency 'gem-release'
end
