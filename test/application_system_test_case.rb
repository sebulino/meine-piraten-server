require "test_helper"

# Chrome 158 rejects origin "*" in the CDP command Storage.clearDataForOrigin
# ("invalid argument: * is not a valid URL"). Capybara 3.40.0, the latest
# release, sends exactly that as the last step of every session reset, so each
# system test errors in teardown. Everything before that step (closing extra
# windows, navigating to about:blank) has already run when it raises, so we
# finish the job by clearing cookies, the only browser storage this app uses.
# Remove this once a Capybara release no longer sends origin "*".
module ChromeStorageResetFix
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError => e
    raise unless e.message.include?("* is not a valid URL")

    execute_cdp("Network.clearBrowserCookies")
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetFix)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include Devise::Test::IntegrationHelpers

  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
