require "fastlane"
require "spaceship"

key_id = ENV["APP_STORE_CONNECT_API_KEY_KEY_ID"] || ENV["APP_STORE_CONNECT_KEY_ID"]
issuer_id = ENV["APP_STORE_CONNECT_API_KEY_ISSUER_ID"] || ENV["APP_STORE_CONNECT_ISSUER_ID"]
raw_key = ENV["ASC_KEY_CONTENT"] || ENV["APP_STORE_CONNECT_API_KEY_KEY"] || ENV["APP_STORE_CONNECT_PRIVATE_KEY"]
key_filepath = ENV["APP_STORE_CONNECT_API_KEY_KEY_FILEPATH"]
key_content = raw_key || (key_filepath && File.exist?(key_filepath) ? File.read(key_filepath) : nil)

unless key_id && issuer_id && key_content
  abort "❌ 缺少 App Store Connect API Key 环境变量 (APP_STORE_CONNECT_API_KEY_KEY_ID, APP_STORE_CONNECT_API_KEY_ISSUER_ID, APP_STORE_CONNECT_API_KEY_KEY)"
end

token = Spaceship::ConnectAPI::Token.create(
  key_id: key_id,
  issuer_id: issuer_id,
  key: key_content.include?("BEGIN PRIVATE KEY") ? key_content : Base64.decode64(key_content),
  is_key_content_base64: false,
  in_house: false
)
Spaceship::ConnectAPI.token = token

app = Spaceship::ConnectAPI::App.find("com.never88gone.thlredhaw")
abort "❌ 未找到应用 com.never88gone.thlredhaw" unless app

tv_ver = app.get_app_store_versions.find { |v| v.platform == "TV_OS" }
abort "❌ 未找到 tvOS App Store 版本" unless tv_ver

puts "📱 找到 tvOS 版本: #{tv_ver.version_string} (状态: #{tv_ver.app_store_state})"

locales = {
  "zh-Hans" => File.expand_path("../screenshots/zh-Hans", __dir__),
  "en-US" => File.expand_path("../screenshots/en-US", __dir__)
}

locales.each do |locale_code, dir_path|
  files = Dir.glob("#{dir_path}/*.png").sort
  next if files.empty?

  loc = tv_ver.get_app_store_version_localizations.find { |l| l.locale == locale_code }
  unless loc
    puts "⚙️ 创建本地化语言 #{locale_code}..."
    loc = tv_ver.create_app_store_version_localization(attributes: { locale: locale_code })
  end

  puts "🌐 同步语言截图: #{locale_code} (#{files.count} 张)"
  set = loc.get_app_screenshot_sets.find { |s| s.screenshot_display_type == "APP_APPLE_TV" }
  unless set
    set = loc.create_app_screenshot_set(attributes: { screenshotDisplayType: "APP_APPLE_TV" })
  end

  existing = Array(set.app_screenshots)
  if existing.any?
    puts "  🗑️ 清理旧截图 #{existing.count} 张..."
    existing.each(&:delete!)
  end

  files.each_with_index do |file_path, idx|
    file_name = File.basename(file_path)
    puts "  ⬆️ [#{idx + 1}/#{files.count}] 上传 #{file_name}..."
    shot = set.upload_screenshot(path: file_path, wait_for_processing: true)
    puts "  ✅ 完成: #{file_name} (ID: #{shot.id})"
  end
end

puts "🎉 所有语言 Apple TV 屏幕快照已同步完毕！"
