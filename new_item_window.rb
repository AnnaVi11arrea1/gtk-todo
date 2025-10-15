module Todo
  class NewItemWindow < Gtk::Window
    
    # Register the class in the GLib world
    type_register

    class << self
      def init
        # Set the template from the resources binary
        set_template resource: '/com/iridakos/gtk-todo/ui/new_item_window.ui'

        # bind the windows widgets.
        bind_template_child 'id_value_label'
        bind_template_child 'title_text_entry'
        bind_template_child 'notes_text_view'git com
        bind_template_child 'priority_combo_box'
        bind_template_child 'cancel_button'
        bind_template_child 'save_button'
      end
    end

    def initialize(application, item)
      super application: application
      set_title "ToDo item #{item.id} - #{item.is_new? ? 'Create' : 'Edit' } Mode"

        id_value_label.text = item.id if item.id
        # title_text_entry is a GtkTextView in the UI; set its buffer text
        title_text_entry.buffer.text = item.title if item.title
        notes_text_view.buffer.text = item.notes if item.notes

        # Configure the combo box
        model = Gtk::ListStore.new(String)
        Todo::Item::PRIORITIES.each do |priority|
            iterator = model.append
            iterator[0] = priority
        end

        priority_combo_box.model = model
        renderer = Gtk::CellRendererText.new
        priority_combo_box.pack_start(renderer, true)
        priority_combo_box.set_attributes(renderer, "text" => 0)
        priority_combo_box.set_active(Todo::Item::PRIORITIES.index(item.priority)) if item.priority
        
        # cancel button
        cancel_button.signal_connect 'clicked' do |button|
            close
        end

        # save button
      save_button.signal_connect 'clicked' do |button|
      # title_text_entry is a GtkTextView, read text from its buffer
      item.title = title_text_entry.buffer.text
      item.notes = notes_text_view.buffer.text
      item.priority = priority_combo_box.active_iter.get_value(0) if priority_combo_box.active_iter
      item.save!

      # Close this window first
      close

      # Locate the application windows
      application_window = application.refresh_items
      application_window.load_todo_items

      # REFRESH DISABLED FOR REPRO
      # Temporarily disabled the scheduled refresh to determine whether
      # calling `application.refresh_items` after save triggers the abort.
      # To re-enable, restore the GLib::Idle.add block and call
      # application.refresh_items in it.
      # application.refresh_items if application.respond_to?(:refresh_items)
    end
    end
  end
end