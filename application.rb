module ToDo
  class Application < Gtk::Application
    attr_accessor :user_data_path
    def initialize
      super 'com.iridakos.gtk-todo', Gio::ApplicationFlags::FLAGS_NONE

      @user_data_path = File.expand_path('~/gtk-todo-tutorial')
      unless File.directory?(@user_data_path)
        puts "First run. Creating user's application path: #{@user_data_path}"
        FileUtils.mkdir_p(@user_data_path)
      end

      signal_connect :activate do |application|
        window = Todo::ApplicationWindow.new(application)
        # keep a reference to the main window so other parts of the app
        # can safely ask it to refresh without searching the windows list
        @main_window = window
        window.present
      end
    end

    # Request the main window to refresh its items. This centralizes the
    # refresh logic and avoids scanning application.windows (which can be
    # racy while windows are being created/destroyed).
    def refresh_items
      if @main_window && @main_window.respond_to?(:load_todo_items)
        @main_window.load_todo_items
      end
    end
  end
end

# com.iridakos.gtk-todo is the application's ID
# (reverse domain name notation)
# :flags_none means no special behavior is requested