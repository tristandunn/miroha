# frozen_string_literal: true

require "capybara"
require "selenium-webdriver"

Capybara.server = :puma, { Silent: true }
Capybara.javascript_driver = :selenium_chrome_headless_pinned

Capybara.register_driver :selenium_chrome_headless_pinned do |app|
  driver = Capybara.drivers[:selenium_chrome_headless].call(app)
  driver.options[:options].add_argument("--no-sandbox")
  driver.options[:options].add_argument("--headless=new")
  driver.options[:options].add_argument("--window-size=1280,1024")
  driver.options[:options].add_argument("--disable-site-isolation-trials")

  if Gem.loaded_specs["capybara"].version > Gem::Version.new("3.40.0")
    raise "Check if the workaround in #{__FILE__} is still needed. (teamcapybara/capybara#2865)"
  end

  # Chrome 158 rejects the wildcard origin Capybara 3.40.0 passes when
  # resetting sessions.
  driver.options[:options].browser_version = "157"

  driver
end

module Selenium
  module WebDriver
    module Error
      class UnknownError
        alias old_initialize initialize

        def initialize(message = nil)
          if message&.include?("Node with given id does not belong to the document")
            raise StaleElementReferenceError.new(message)
          end

          old_initialize(message)
        end
      end
    end
  end
end

Selenium::WebDriver.logger.level = :error
