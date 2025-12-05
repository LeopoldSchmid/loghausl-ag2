require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Use headless Chrome with mobile dimensions (iPhone X)
  driven_by :selenium, using: :headless_chrome, screen_size: [375, 812] do |options|
    options.add_argument("--disable-search-engine-choice-screen")
  end
end
