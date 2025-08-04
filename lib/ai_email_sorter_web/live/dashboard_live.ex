defmodule AiEmailSorterWeb.DashboardLive do
  use AiEmailSorterWeb, :live_view

  alias AiEmailSorter.{Accounts, EmailSorter}
  alias AiEmailSorter.EmailSorter.Category

    @impl true
  def mount(_params, session, socket) do
    user_id = session["user_id"]

    if user_id do
      user = Accounts.get_user!(user_id)
      categories = EmailSorter.list_categories_for_user(user)
      emails = EmailSorter.list_emails_for_user(user) |> EmailSorter.preload_categories()

      # Subscribe to email updates for this user
      Phoenix.PubSub.subscribe(AiEmailSorter.PubSub, "user_#{user.id}_emails")

      socket =
        socket
        |> assign(:user, user)
        |> assign(:categories, categories)
        |> assign(:emails, emails)
        |> assign(:selected_category, nil)
        |> assign(:processing_emails, false)
        |> assign(:selected_email_ids, [])
        |> assign(:selected_email, nil)
        |> assign(:show_email_modal, false)
        |> assign(:page_title, "Dashboard")
        |> assign(:selected_gmail_account, nil)
        |> assign(:selected_emails, MapSet.new())

      {:ok, socket}
    else
      {:ok, redirect(socket, to: "/")}
    end
  end




    @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, params) do
    case params do
      %{"account_id" => account_id} ->
        # User is switching to a specific Gmail account
        case Accounts.get_gmail_account!(account_id) do
          gmail_account when gmail_account.user_id == socket.assigns.user.id ->
                        # Filter emails by the Gmail account's email address
            filtered_emails = EmailSorter.list_emails_for_user(socket.assigns.user)
                            |> Enum.filter(fn email ->
                              # Filter emails that were sent to this Gmail account
                              # Check if the email was sent TO this Gmail account
                              # The email.to field contains the full email address with quotes and angle brackets
                              email.to && (String.contains?(email.to, gmail_account.email) ||
                                          String.contains?(email.to, String.replace(gmail_account.email, "@", "")))
                            end)
                            |> EmailSorter.preload_categories()

            socket
            |> assign(:page_title, "Dashboard - #{gmail_account.email}")
            |> assign(:selected_gmail_account, gmail_account)
            |> assign(:emails, filtered_emails)
            |> assign(:selected_emails, MapSet.new())

          _ ->
            # Invalid account or account doesn't belong to user
            socket
            |> assign(:page_title, "Dashboard")
            |> assign(:selected_gmail_account, nil)
        end

      _ ->
        # No account specified, show all emails
        emails = EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
        socket
        |> assign(:page_title, "Dashboard")
        |> assign(:selected_gmail_account, nil)
        |> assign(:emails, emails)
        |> assign(:selected_emails, MapSet.new())
    end
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Category")
    |> assign(:category, %Category{})
  end

    @impl true
  def handle_event("process-emails", _params, socket) do
    user = socket.assigns.user

    # Start background processing with LiveView PID
    Task.start(fn ->
      case socket.assigns.selected_gmail_account do
        nil ->
          # Process all emails for the user
          AiEmailSorter.EmailProcessor.process_user_emails(user.id, self())
        gmail_account ->
          # Process emails for the specific Gmail account
          AiEmailSorter.EmailProcessor.process_gmail_account_emails(gmail_account, self())
      end
    end)

    {:noreply,
     socket
     |> assign(:processing_emails, true)
     |> put_flash(:info, "Email processing started. This may take a few minutes.")}
  end

  def handle_event("refresh-watch", _params, socket) do
    user = socket.assigns.user

    case AiEmailSorter.GmailWatchManager.refresh_watch_for_user(user) do
      {:ok, message} ->
        {:noreply, put_flash(socket, :info, message)}

      {:error, error} ->
        {:noreply, put_flash(socket, :error, "Failed to refresh watch: #{error}")}
    end
  end


  def handle_event("select-category", %{"id" => category_id}, socket) do
    category = EmailSorter.get_category!(category_id)
    base_emails = EmailSorter.list_emails_for_category(socket.assigns.user, category_id) |> EmailSorter.preload_categories()

    # Apply Gmail account filtering if a specific account is selected
    emails = case socket.assigns.selected_gmail_account do
      nil -> base_emails
      gmail_account ->
        base_emails
        |> Enum.filter(fn email ->
          # Check if the email was sent TO this Gmail account
          email.to && String.contains?(email.to, gmail_account.email)
        end)
    end

    {:noreply,
     socket
     |> assign(:selected_category, category)
     |> assign(:emails, emails)}
  end

  def handle_event("clear-selection", _params, socket) do
    base_emails = EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()

    # Apply Gmail account filtering if a specific account is selected
    emails = case socket.assigns.selected_gmail_account do
      nil -> base_emails
      gmail_account ->
        base_emails
        |> Enum.filter(fn email ->
          # Check if the email was sent TO this Gmail account
          email.to && String.contains?(email.to, gmail_account.email)
        end)
    end

    {:noreply,
     socket
     |> assign(:selected_category, nil)
     |> assign(:emails, emails)}
  end

    def handle_event("show-email", %{"id" => email_id}, socket) do
    email = EmailSorter.get_email!(email_id) |> EmailSorter.preload_categories()

    {:noreply,
     socket
     |> assign(:selected_email, email)
     |> assign(:show_email_modal, true)}
  end

  def handle_event("close-email-modal", _params, socket) do
    {:noreply,
     socket
     |> assign(:selected_email, nil)
     |> assign(:show_email_modal, false)}
  end

  def handle_event("archive-email", %{"id" => email_id}, socket) do
    email = EmailSorter.get_email!(email_id)

            case AiEmailSorter.GmailService.archive_email(socket.assigns.user, email.gmail_id) do
          {:ok, _} ->
            _updated_email = EmailSorter.update_email(email, %{archived_at: DateTime.utc_now()})
        emails = if socket.assigns.selected_category do
          EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
        else
          EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
        end

            {:noreply,
     socket
     |> assign(:emails, emails)
     |> assign(:selected_emails, MapSet.new())
     |> put_flash(:info, "Email archived successfully.")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Failed to archive email.")}
    end
  end

  def handle_event("bulk-archive", %{"email_ids" => email_ids}, socket) do
    user = socket.assigns.user

    # Parse email_ids if it's a string
    email_ids_list = case email_ids do
      email_ids when is_binary(email_ids) ->
        case Jason.decode(email_ids) do
          {:ok, decoded} -> decoded
          :error -> []
        end
      email_ids when is_list(email_ids) -> email_ids
      _ -> []
    end

    # Process emails in background
    Task.start(fn ->
      Enum.each(email_ids_list, fn email_id ->
        email = EmailSorter.get_email!(email_id)
        case AiEmailSorter.GmailService.archive_email(user, email.gmail_id) do
          {:ok, _} ->
            EmailSorter.update_email(email, %{archived_at: DateTime.utc_now()})
          {:error, _} ->
            :error
        end
      end)
    end)

    # Refresh emails list
    emails = if socket.assigns.selected_category do
      EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
    else
      EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
    end

    {:noreply,
     socket
     |> assign(:emails, emails)
     |> put_flash(:info, "Bulk archive started. This may take a few minutes.")}
  end

  def handle_event("bulk-delete", %{"email_ids" => email_ids}, socket) do
    user = socket.assigns.user

    # Parse email_ids if it's a string
    email_ids_list = case email_ids do
      email_ids when is_binary(email_ids) ->
        case Jason.decode(email_ids) do
          {:ok, decoded} -> decoded
          :error -> []
        end
      email_ids when is_list(email_ids) -> email_ids
      _ -> []
    end

    # Process emails in background
    Task.start(fn ->
      Enum.each(email_ids_list, fn email_id ->
        email = EmailSorter.get_email!(email_id)
        # Delete from Gmail and local database
        case AiEmailSorter.GmailService.delete_email(user, email.gmail_id) do
          {:ok, _} ->
            EmailSorter.delete_email(email)
          {:error, _} ->
            # Still delete from local database even if Gmail deletion fails
            EmailSorter.delete_email(email)
        end
      end)
    end)

    # Refresh emails list
    emails = if socket.assigns.selected_category do
      EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
    else
      EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
    end

    {:noreply,
     socket
     |> assign(:emails, emails)
     |> put_flash(:info, "Bulk delete started. This may take a few minutes.")}
  end

    def handle_event("unsubscribe-email", %{"id" => email_id}, socket) do
    email = EmailSorter.get_email!(email_id)

    # Use AI agent to unsubscribe by finding and following unsubscribe links
    case AiEmailSorter.AIUnsubscribeAgent.unsubscribe_from_email(socket.assigns.user, email) do
      {:ok, message} ->
        # Mark email as unsubscribed in database
        EmailSorter.update_email(email, %{unsubscribed_at: DateTime.utc_now()})

        # Refresh emails list
        emails = if socket.assigns.selected_category do
          EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
        else
          EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
        end

        {:noreply,
         socket
         |> assign(:emails, emails)
         |> put_flash(:info, message)}

      {:error, error} ->
        {:noreply, put_flash(socket, :error, "Failed to unsubscribe: #{error}")}
    end
  end

    def handle_event("bulk-unsubscribe", %{"email_ids" => email_ids}, socket) do
    user = socket.assigns.user

    # Parse email_ids if it's a string
    email_ids_list = case email_ids do
      email_ids when is_binary(email_ids) ->
        case Jason.decode(email_ids) do
          {:ok, decoded} -> decoded
          :error -> []
        end
      email_ids when is_list(email_ids) -> email_ids
      _ -> []
    end

    # Process emails in background
    Task.start(fn ->
      Enum.each(email_ids_list, fn email_id ->
        email = EmailSorter.get_email!(email_id)

        case AiEmailSorter.AIUnsubscribeAgent.unsubscribe_from_email(user, email) do
          {:ok, _} ->
            EmailSorter.update_email(email, %{unsubscribed_at: DateTime.utc_now()})
          {:error, _} ->
            :error
        end
      end)
    end)

    # Refresh emails list
    emails = if socket.assigns.selected_category do
      EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
    else
      EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
    end

    {:noreply,
     socket
     |> assign(:emails, emails)
     |> put_flash(:info, "Bulk unsubscribe started. This may take a few minutes.")}
  end

  defp extract_domain(email_address) do
    case String.split(email_address, "@") do
      [_, domain] -> domain
      _ -> "unknown"
    end
  end

  def handle_event("select-all-emails", _params, socket) do
    # Toggle select all state
    selected_emails = socket.assigns[:selected_emails] || MapSet.new()

    if MapSet.size(selected_emails) == length(socket.assigns.emails) do
      # If all emails are selected, deselect all
      {:noreply, assign(socket, :selected_emails, MapSet.new())}
    else
      # Select all emails
      all_email_ids = socket.assigns.emails |> Enum.map(&(&1.id)) |> MapSet.new()
      {:noreply, assign(socket, :selected_emails, all_email_ids)}
    end
  end

  def handle_event("toggle-email-selection", %{"id" => email_id}, socket) do
    # Toggle individual email selection
    email_id = String.to_integer(email_id)
    selected_emails = socket.assigns[:selected_emails] || MapSet.new()

    if MapSet.member?(selected_emails, email_id) do
      # Remove from selection
      new_selected = MapSet.delete(selected_emails, email_id)
      {:noreply, assign(socket, :selected_emails, new_selected)}
    else
      # Add to selection
      new_selected = MapSet.put(selected_emails, email_id)
      {:noreply, assign(socket, :selected_emails, new_selected)}
    end
  end

  def handle_event("delete-email", %{"id" => email_id}, socket) do
    user = socket.assigns.user
    email = EmailSorter.get_email!(email_id)

    # Delete from Gmail and local database
    case AiEmailSorter.GmailService.delete_email(user, email.gmail_id) do
      {:ok, _} ->
        EmailSorter.delete_email(email)
        {:noreply, put_flash(socket, :info, "Email deleted successfully.")}
      {:error, _} ->
        # Still delete from local database even if Gmail deletion fails
        EmailSorter.delete_email(email)
        {:noreply, put_flash(socket, :info, "Email deleted from local database.")}
    end
  end

  @impl true
  def handle_info({AiEmailSorterWeb.CategoryLive.FormComponent, {:saved, category}}, socket) do
    {:noreply, stream_insert(socket, :categories, category)}
  end

  @impl true
  def handle_info({:email_processed, _email}, socket) do
    # Refresh emails list when new emails are processed
    emails = if socket.assigns.selected_category do
      EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
    else
      EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
    end

    {:noreply,
     socket
     |> assign(:emails, emails)
     |> assign(:selected_emails, MapSet.new())
     |> put_flash(:info, "New email processed and categorized!")}
  end

  def handle_info({:email_processing_complete, %{successful: successful, failed: failed}}, socket) do
    {:noreply,
     socket
     |> assign(:processing_emails, false)
     |> put_flash(:info, "Email processing complete. #{successful} emails processed successfully, #{failed} failed.")}
  end

  def handle_info({:email_processing_error, error}, socket) do
    {:noreply,
     socket
     |> put_flash(:error, error)}
  end

  def handle_info({:emails_updated, _user_id}, socket) do
    # Refresh emails list when new emails are processed
    emails = if socket.assigns.selected_category do
      EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
    else
      EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
    end

    {:noreply,
     socket
     |> assign(:emails, emails)
     |> assign(:selected_emails, MapSet.new())
     |> put_flash(:info, "New emails processed and categorized!")}
  end

  def handle_info({:email_saved, _email}, socket) do
    # Refresh emails list when a new email is saved (before AI processing)
    emails = if socket.assigns.selected_category do
      EmailSorter.list_emails_for_category(socket.assigns.user, socket.assigns.selected_category.id) |> EmailSorter.preload_categories()
    else
      EmailSorter.list_emails_for_user(socket.assigns.user) |> EmailSorter.preload_categories()
    end

    {:noreply,
     socket
     |> assign(:emails, emails)
     |> assign(:selected_emails, MapSet.new())
     |> put_flash(:info, "New email received!")}
  end


end
