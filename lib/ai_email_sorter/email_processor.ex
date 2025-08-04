defmodule AiEmailSorter.EmailProcessor do
  @moduledoc """
  Background processor for fetching, categorizing, and archiving emails.
  """

  alias AiEmailSorter.{Accounts, EmailSorter, GmailService, AIService}

  def process_user_emails(user_id) do
    user = Accounts.get_user!(user_id)
    categories = EmailSorter.list_categories_for_user(user)

    IO.inspect("Processing emails for user: #{user.email}")
    IO.inspect("Found categories: #{length(categories)}")
    IO.inspect("Category names: #{Enum.map(categories, & &1.name)}")

    if categories == [] do
      IO.inspect("No categories found - skipping AI categorization")
      {:error, "No categories defined. Please create categories first."}
    else
      case GmailService.fetch_recent_emails(user, 2) do
        {:ok, messages} ->
          IO.inspect("Found #{length(messages)} messages to process")
          process_messages(messages, user, categories)

        {:error, error} ->
          IO.inspect("Failed to fetch emails: #{error}")
          {:error, "Failed to fetch emails: #{error}"}
      end
    end
  end

  def process_user_emails(user_id, pid) do
    user = Accounts.get_user!(user_id)
    categories = EmailSorter.list_categories_for_user(user)
    if categories == [] do
      send(pid, {:email_processing_error, "No categories defined. Please create categories first."})
      {:error, "No categories defined. Please create categories first."}
    else
      IO.inspect("🚀 Processing user: #{user.email}")
      IO.inspect("🚀 Calling fetch_recent_emails with max_results: 5")

      case GmailService.fetch_recent_emails(user, 5) do
        {:ok, messages} ->
          IO.inspect("📧 Received #{length(messages)} messages from Gmail API")
          process_messages_with_liveview(messages, user, categories, pid)

        {:error, error} ->
          send(pid, {:email_processing_error, "Failed to fetch emails: #{error}"})
          {:error, "Failed to fetch emails: #{error}"}
      end
    end
  end

  def process_gmail_account_emails(gmail_account, pid) do
    user = Accounts.get_user!(gmail_account.user_id)
    categories = EmailSorter.list_categories_for_user(user)

    if categories == [] do
      send(pid, {:email_processing_error, "No categories defined. Please create categories first."})
      {:error, "No categories defined. Please create categories first."}
    else
      IO.inspect("🚀 Processing Gmail account: #{gmail_account.email}")
      IO.inspect("🚀 Calling fetch_recent_unread_emails_for_account with max_results: 5")

      case GmailService.fetch_recent_unread_emails_for_account(gmail_account, 5) do
        {:ok, messages} ->
          IO.inspect("📧 Received #{length(messages)} messages from Gmail API")
          process_messages_with_liveview_for_account(messages, gmail_account, categories, pid)

        {:error, error} ->
          send(pid, {:email_processing_error, "Failed to fetch emails: #{error}"})
          {:error, "Failed to fetch emails: #{error}"}
      end
    end
  end

  defp process_messages(messages, user, categories) do
    results = Enum.map(messages, fn message ->
      process_single_message(message, user, categories)
    end)

    successful = Enum.count(results, fn {status, _} -> status == :ok end)
    failed = Enum.count(results, fn {status, _} -> status == :error end)

    {:ok, %{successful: successful, failed: failed, results: results}}
  end

  defp process_messages_with_liveview(messages, user, categories, pid) do
    results = Enum.map(messages, fn message ->
      result = process_single_message_with_liveview(message, user, categories, pid)
      send(pid, {:email_processed, result})
      result
    end)

    successful = Enum.count(results, fn {status, _} -> status == :ok end)
    failed = Enum.count(results, fn {status, _} -> status == :error end)

    send(pid, {:email_processing_complete, %{successful: successful, failed: failed}})
    {:ok, %{successful: successful, failed: failed, results: results}}
  end

  defp process_messages_with_liveview_for_account(messages, gmail_account, categories, pid) do
    results = Enum.map(messages, fn message ->
      result = process_single_message_with_liveview_for_account(message, gmail_account, categories, pid)
      send(pid, {:email_processed, result})
      result
    end)

    successful = Enum.count(results, fn {status, _} -> status == :ok end)
    failed = Enum.count(results, fn {status, _} -> status == :error end)

    send(pid, {:email_processing_complete, %{successful: successful, failed: failed}})
    {:ok, %{successful: successful, failed: failed, results: results}}
  end

  defp process_single_message(message, user, categories) do
    IO.inspect("Processing single message: #{message["id"]}")
    IO.inspect("Categories passed to process_single_message: #{length(categories)}")

    case GmailService.fetch_email_details(user, message["id"]) do
      {:ok, email_data} ->
        IO.inspect("Fetched email details for: #{email_data.subject}")
        case create_or_update_email(email_data, user) do
          {:ok, email} ->
            IO.inspect("Email saved/updated with AI categorization")
            IO.inspect("AI processing successful")
            case archive_email_in_gmail(user, email.gmail_id) do
              {:ok, _} ->
                IO.inspect("Email archived successfully")
                {:ok, "Email processed and archived successfully"}

              {:error, error} ->
                IO.inspect("⚠️ Failed to archive email: #{error}")
                IO.inspect("💡 Email was processed and saved, but archiving failed")
                # Still return success since the email was processed and saved
                {:ok, "Email processed successfully (archiving failed: #{error})"}
            end

          {:error, error} ->
            IO.inspect("Failed to save email: #{error}")
            {:error, "Failed to save email: #{error}"}
        end

      {:error, error} ->
        IO.inspect("Failed to fetch email details: #{error}")
        {:error, "Failed to fetch email details: #{error}"}
    end
  end

  defp process_single_message_with_liveview(message, user, categories, pid) do
    case GmailService.fetch_email_details(user, message["id"]) do
      {:ok, email_data} ->
        case create_or_update_email(email_data, user) do
          {:ok, email} ->
            # Send immediate update when email is saved (AI categorization already done)
            send(pid, {:email_saved, email})

            case archive_email_in_gmail(user, email.gmail_id) do
              {:ok, _} ->
                send(pid, {:email_processed, email})
                {:ok, "Email processed and archived successfully"}

              {:error, error} ->
                IO.inspect("⚠️ Failed to archive email: #{error}")
                IO.inspect("💡 Email was processed and saved, but archiving failed")
                # Send a warning message but don't treat as complete failure
                send(pid, {:email_processing_warning, "Email processed but archiving failed: #{error}"})
                {:ok, "Email processed successfully (archiving failed: #{error})"}
            end

          {:error, error} ->
            send(pid, {:email_processing_error, "Failed to save email: #{error}"})
            {:error, "Failed to save email: #{error}"}
        end

      {:error, error} ->
        send(pid, {:email_processing_error, "Failed to fetch email details: #{error}"})
        {:error, "Failed to fetch email details: #{error}"}
    end
  end

  defp create_or_update_email(email_data, user) do
    # Get categories for AI categorization
    categories = EmailSorter.list_categories_for_user(user)

    # Build email content for AI processing
    email_content = build_email_content_from_data(email_data)

    # Categorize email with AI before database insertion
    ai_attrs = case categorize_email_with_ai(email_content, categories) do
      {:ok, category, summary} ->
        IO.inspect("✅ Email categorized as: #{category.name}")
        if summary do
          IO.inspect("✅ Email summarized: #{String.slice(summary, 0, 100)}...")
        else
          IO.inspect("✅ Email categorized but no summary available")
        end
        %{
          category_id: category.id,
          ai_summary: summary,
          processed_at: DateTime.utc_now()
        }

      {:ok, category, nil} ->
        IO.inspect("✅ Email categorized as: #{category.name} (no summary)")
        %{
          category_id: category.id,
          processed_at: DateTime.utc_now()
        }

      {:error, _error} ->
        IO.inspect("❌ AI categorization failed - saving without category")
        %{
          processed_at: DateTime.utc_now()
        }
    end

    # Merge basic email data with AI results
    attrs = Map.merge(%{
      gmail_id: email_data.id,
      subject: email_data.subject,
      from: email_data.from,
      to: email_data.to,
      body: email_data.body,
      user_id: user.id
    }, ai_attrs)

    case EmailSorter.get_email_by_gmail_id(email_data.id, user.id) do
      nil ->
        EmailSorter.create_email(attrs)

      email ->
        EmailSorter.update_email(email, attrs)
    end
  end



  defp build_email_content(email) do
    """
    Subject: #{email.subject}
    From: #{email.from}
    To: #{email.to}

    Body:
    #{email.body}
    """
  end

  defp build_email_content_from_data(email_data) do
    """
    Subject: #{email_data.subject}
    From: #{email_data.from}
    To: #{email_data.to}

    Body:
    #{email_data.body}
    """
  end

  defp categorize_email_with_ai(email_content, categories) do
    # Debug: Log the email being processed
    IO.inspect("Processing email with AI before database insertion")
    IO.inspect("Available categories: #{length(categories)}")
    IO.inspect("Categories: #{Enum.map(categories, & &1.name)}")

    # Check if we have categories
    if length(categories) == 0 do
      IO.inspect("No categories found - skipping AI categorization")
      {:error, "No categories available"}
    else
      # Categorize email
      case AIService.categorize_email(email_content, categories) do
        {:ok, category} ->
          IO.inspect("Email categorized as: #{category.name}")
          # Summarize email
          case AIService.summarize_email(email_content) do
            {:ok, summary} ->
              if summary do
                IO.inspect("Email summarized: #{String.slice(summary, 0, 100)}...")
              else
                IO.inspect("Email categorized but no summary available")
              end
              {:ok, category, summary}

            {:error, error} ->
              IO.inspect("Summarization failed: #{error}")
              # Return category without summary
              {:ok, category, nil}
          end

        {:error, error} ->
          IO.inspect("Categorization failed: #{error}")
          {:error, error}
      end
    end
  end

  defp archive_email_in_gmail(user, gmail_id) do
    GmailService.archive_email(user, gmail_id)
  end

  defp process_single_message_with_liveview_for_account(message, gmail_account, categories, pid) do
    IO.inspect("Processing single message for account #{gmail_account.email}: #{message["id"]}")
    IO.inspect("Categories passed to process_single_message: #{length(categories)}")

    case GmailService.fetch_email_details_for_account(gmail_account, message["id"]) do
      {:ok, email_data} ->
        IO.inspect("Fetched email details for: #{email_data.subject}")
        user = Accounts.get_user!(gmail_account.user_id)
        case create_or_update_email(email_data, user) do
          {:ok, email} ->
            IO.inspect("Email saved/updated with AI categorization")
            IO.inspect("AI processing successful")
            case archive_email_in_gmail_for_account(gmail_account, email.gmail_id) do
              {:ok, _} ->
                IO.inspect("Email archived successfully")
                {:ok, "Email processed and archived successfully"}

              {:error, error} ->
                IO.inspect("Failed to archive email: #{error}")
                {:error, "Failed to archive email: #{error}"}
            end

          {:error, error} ->
            IO.inspect("Failed to save email: #{error}")
            {:error, "Failed to save email: #{error}"}
        end

      {:error, error} ->
        IO.inspect("Failed to fetch email details: #{error}")
        {:error, "Failed to fetch email details: #{error}"}
    end
  end

  defp archive_email_in_gmail_for_account(gmail_account, gmail_id) do
    GmailService.archive_email_for_account(gmail_account, gmail_id)
  end
end
