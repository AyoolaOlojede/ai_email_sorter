defmodule AiEmailSorterWeb.DashboardLiveTest do
  use AiEmailSorterWeb.ConnCase
  import Phoenix.LiveViewTest
  import Mock

  alias AiEmailSorter.Accounts
  alias AiEmailSorter.EmailSorter
  alias AiEmailSorter.GmailService
  alias AiEmailSorter.AIUnsubscribeAgent
  alias AiEmailSorter.EmailProcessor

  @test_user %AiEmailSorter.Accounts.User{
    id: 1,
    name: "Test User",
    email: "test@example.com",
    google_id: "google123",
    access_token: "fake_access_token",
    refresh_token: "fake_refresh_token",
    token_expires_at: DateTime.utc_now()
  }

  @test_gmail_account %AiEmailSorter.Accounts.GmailAccount{
    id: 1,
    email: "test@gmail.com",
    google_id: "google123",
    access_token: "fake_access_token",
    refresh_token: "fake_refresh_token",
    token_expires_at: DateTime.utc_now(),
    user_id: 1,
    is_primary: true
  }

  @test_categories [
    %AiEmailSorter.EmailSorter.Category{id: 1, name: "Work", description: "Work-related emails", user_id: 1},
    %AiEmailSorter.EmailSorter.Category{id: 2, name: "Personal", description: "Personal emails", user_id: 1}
  ]

  @test_emails [
    %AiEmailSorter.EmailSorter.Email{
      id: 1,
      subject: "Test Email 1",
      from: "sender1@example.com",
      to: "test@gmail.com",
      body: "Test body 1",
      category_id: 1,
      user_id: 1,
      processed_at: DateTime.utc_now(),
      inserted_at: DateTime.utc_now(),
      updated_at: DateTime.utc_now(),
      gmail_id: "msg123",
      ai_summary: "Test summary 1",
      unsubscribed_at: nil,
      archived_at: nil,
      category: %AiEmailSorter.EmailSorter.Category{id: 1, name: "Work", description: "Work-related emails", user_id: 1}
    },
    %AiEmailSorter.EmailSorter.Email{
      id: 2,
      subject: "Test Email 2",
      from: "sender2@example.com",
      to: "test@gmail.com",
      body: "Test body 2",
      category_id: 2,
      user_id: 1,
      processed_at: DateTime.utc_now(),
      inserted_at: DateTime.utc_now(),
      updated_at: DateTime.utc_now(),
      gmail_id: "msg456",
      ai_summary: "Test summary 2",
      unsubscribed_at: nil,
      archived_at: nil,
      category: %AiEmailSorter.EmailSorter.Category{id: 2, name: "Personal", description: "Personal emails", user_id: 1}
    }
  ]

  defp authenticated_conn(conn) do
    conn
    |> fetch_session()
    |> put_session(:user_id, @test_user.id)
  end

  describe "rendering" do
    test "renders dashboard successfully", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, _view, html} = live(conn, ~p"/dashboard")
          assert html =~ "Recent Emails"
          assert html =~ "Categories"
        end
      end
    end

    test "rendering displays emails and categories", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          get_email!: fn _id -> Enum.at(@test_emails, 0) end,
          get_category!: fn _id -> Enum.at(@test_categories, 0) end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Should display emails
          assert has_element?(view, "h4", "Test Email 1")
          assert has_element?(view, "h4", "Test Email 2")

          # Should display categories
          assert has_element?(view, "button", "Work")
          assert has_element?(view, "button", "Personal")
        end
      end
    end
  end

  describe "filtering" do
    test "filters emails by category", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          get_category!: fn _id -> Enum.at(@test_categories, 0) end,
          list_emails_for_category: fn _user, _category_id -> [Enum.at(@test_emails, 0)] end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click on Work category
          view |> element("button", "Work") |> render_click()

          # Should only show Work emails
          assert has_element?(view, "h4", "Test Email 1")
          refute has_element?(view, "h4", "Test Email 2")
        end
      end
    end

    test "clears selection", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click on All Emails button to clear selection
          view |> element("button", "All Emails") |> render_click()

          # Should show all emails
          assert has_element?(view, "h4", "Test Email 1")
          assert has_element?(view, "h4", "Test Email 2")
        end
      end
    end
  end

  describe "modal" do
    test "modal shows email detail modal", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          get_email!: fn _id -> Enum.at(@test_emails, 0) end,
          get_category!: fn _id -> Enum.at(@test_categories, 0) end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click on email subject to open modal
          view |> element("h4", "Test Email 1") |> render_click()

          # Should show modal with email details
          assert has_element?(view, "div", "Email Details")
        end
      end
    end

    test "modal closes email detail modal", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          get_email!: fn _id -> Enum.at(@test_emails, 0) end,
          get_category!: fn _id -> Enum.at(@test_categories, 0) end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Open modal
          view |> element("h4", "Test Email 1") |> render_click()

          # Close modal using the Close button (not the X button)
          view |> element("button", "Close") |> render_click()

          # Modal should be closed
          refute has_element?(view, "div", "Email Details")
        end
      end
    end
  end

  describe "selection" do
    test "selects all emails", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click Select All button
          view |> element("button", "Select All") |> render_click()

          # Should show bulk action buttons
          assert has_element?(view, "button", "Archive All")
          assert has_element?(view, "button", "Delete All")
          assert has_element?(view, "button", "Unsubscribe All")
        end
      end
    end

    test "selects individual emails", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click on first email checkbox
          view |> element("#email-1") |> render_click()

          # Should show individual action buttons for that email
          assert has_element?(view, "button", "Archive")
          assert has_element?(view, "button", "Delete")
          assert has_element?(view, "button", "Unsubscribe")
        end
      end
    end
  end

  describe "bulk actions" do
    test "bulk actions archives selected emails", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          archive_selected_emails: fn _email_ids, _user_id -> {2, nil} end,
          get_email!: fn _id -> Enum.at(@test_emails, 0) end,
          update_email: fn _email, _attrs -> {:ok, Enum.at(@test_emails, 0)} end
        ] do
          with_mock GmailService, [
            archive_email: fn _user, _email -> {:ok, "archived"} end
          ] do
            {:ok, view, _html} = live(conn, ~p"/dashboard")

            # Click Archive All button
            view |> element("button", "Archive All") |> render_click()

            # Should show success message
            assert has_element?(view, "div", "Bulk archive started")
          end
        end
      end
    end

    test "bulk actions deletes selected emails", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          delete_selected_emails: fn _email_ids, _user_id -> {2, nil} end,
          get_email!: fn _id -> Enum.at(@test_emails, 0) end,
          update_email: fn _email, _attrs -> {:ok, Enum.at(@test_emails, 0)} end,
          delete_email: fn _email -> {:ok, Enum.at(@test_emails, 0)} end
        ] do
          with_mock GmailService, [
            delete_email: fn _user, _email -> {:ok, "deleted"} end
          ] do
            {:ok, view, _html} = live(conn, ~p"/dashboard")

            # Click Delete All button
            view |> element("button", "Delete All") |> render_click()

            # Should show success message
            assert has_element?(view, "div", "Bulk delete started")
          end
        end
      end
    end

    test "bulk actions unsubscribes from selected emails", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          unsubscribe_from_selected_emails: fn _email_ids, _user_id -> {2, nil} end,
          get_email!: fn _id -> Enum.at(@test_emails, 0) end,
          update_email: fn _email, _attrs -> {:ok, Enum.at(@test_emails, 0)} end
        ] do
          with_mock AIUnsubscribeAgent, [
            unsubscribe_from_email: fn _email, _user -> {:ok, "unsubscribed"} end
          ] do
            {:ok, view, _html} = live(conn, ~p"/dashboard")

            # Click Unsubscribe All button
            view |> element("button", "Unsubscribe All") |> render_click()

            # Should show success message
            assert has_element?(view, "div", "Bulk unsubscribe started")
          end
        end
      end
    end
  end

  describe "processing" do
    test "processing processes emails", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          with_mock EmailProcessor, [
            process_user_emails: fn _user -> {:ok, 5} end
          ] do
            {:ok, view, _html} = live(conn, ~p"/dashboard")

            # Should display emails
            assert has_element?(view, "h4", "Test Email 1")
            assert has_element?(view, "h4", "Test Email 2")
          end
        end
      end
    end
  end

  describe "account switching" do
    test "account switching switches between Gmail accounts", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end,
        get_gmail_account!: fn _id -> @test_gmail_account end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          with_mock EmailProcessor, [
            process_gmail_account_emails: fn _user, _account -> {:ok, 5} end
          ] do
            {:ok, view, _html} = live(conn, ~p"/dashboard?account_id=1")

            # Should display emails for the selected account
            # The emails should be filtered by the Gmail account email
            assert has_element?(view, "h4", "Test Email 1")
            assert has_element?(view, "h4", "Test Email 2")
          end
        end
      end
    end
  end

  describe "real-time updates" do
    test "real-time updates receives email updates", %{conn: conn} do
      conn = authenticated_conn(conn)

      # Create the new email first
      new_email = %AiEmailSorter.EmailSorter.Email{
        id: 3,
        subject: "New Email",
        from: "new@example.com",
        to: "test@gmail.com",
        body: "New email body",
        category_id: 1,
        user_id: 1,
        processed_at: DateTime.utc_now(),
        inserted_at: DateTime.utc_now(),
        updated_at: DateTime.utc_now(),
        gmail_id: "msg789",
        ai_summary: "New email summary",
        unsubscribed_at: nil,
        archived_at: nil,
        category: %AiEmailSorter.EmailSorter.Category{id: 1, name: "Work", description: "Work-related emails", user_id: 1}
      }

      # Create a list that includes the new email
      emails_with_new = [new_email | @test_emails]

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> emails_with_new end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Send email update message
          send(view.pid, {:email_saved, new_email})

          # Should display the new email
          assert has_element?(view, "h4", "New Email")
        end
      end
    end
  end

  describe "error handling" do
    test "handles authentication errors", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> raise "Authentication failed" end
      ] do
        assert_raise RuntimeError, fn ->
          live(conn, ~p"/dashboard")
        end
      end
    end

    test "handles invalid account ID", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end,
        get_gmail_account!: fn _id -> raise Ecto.NoResultsError, queryable: AiEmailSorter.Accounts.GmailAccount, term: 999 end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          assert_raise Ecto.NoResultsError, fn ->
            live(conn, ~p"/dashboard?account_id=999")
          end
        end
      end
    end

    test "handles empty states", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> [] end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Should show empty state
          assert has_element?(view, "div", "Recent Emails")
        end
      end
    end
  end

  describe "edge cases" do
    test "handles missing category", %{conn: conn} do
      conn = authenticated_conn(conn)

      email_without_category = %AiEmailSorter.EmailSorter.Email{
        id: 1,
        subject: "Test Email",
        from: "sender@example.com",
        to: "test@gmail.com",
        body: "Test body",
        category_id: nil,
        user_id: 1,
        processed_at: DateTime.utc_now(),
        inserted_at: DateTime.utc_now(),
        updated_at: DateTime.utc_now(),
        gmail_id: "msg123",
        ai_summary: "Test summary",
        unsubscribed_at: nil,
        archived_at: nil,
        category: nil
      }

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> [email_without_category] end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Should display email even without category
          assert has_element?(view, "h4", "Test Email")
        end
      end
    end

    test "handles long content", %{conn: conn} do
      conn = authenticated_conn(conn)

      long_email = %AiEmailSorter.EmailSorter.Email{
        id: 1,
        subject: "Very Long Email Subject That Might Overflow The Display Area",
        from: "sender@example.com",
        to: "test@gmail.com",
        body: String.duplicate("Very long email body content. ", 100),
        category_id: 1,
        user_id: 1,
        processed_at: DateTime.utc_now(),
        inserted_at: DateTime.utc_now(),
        updated_at: DateTime.utc_now(),
        gmail_id: "msg123",
        ai_summary: "Very long summary that might also overflow the display area and cause layout issues",
        unsubscribed_at: nil,
        archived_at: nil,
        category: %AiEmailSorter.EmailSorter.Category{id: 1, name: "Work", description: "Work-related emails", user_id: 1}
      }

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> [long_email] end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Should display long email content
          assert has_element?(view, "h4", "Very Long Email Subject That Might Overflow The Display Area")
        end
      end
    end

    test "handles special characters", %{conn: conn} do
      conn = authenticated_conn(conn)

      special_email = %AiEmailSorter.EmailSorter.Email{
        id: 1,
        subject: "Email with <script>alert('xss')</script>",
        from: "sender@example.com",
        to: "test@gmail.com",
        body: "Email with special characters: & < > \" '",
        category_id: 1,
        user_id: 1,
        processed_at: DateTime.utc_now(),
        inserted_at: DateTime.utc_now(),
        updated_at: DateTime.utc_now(),
        gmail_id: "msg123",
        ai_summary: "Summary with special chars: & < > \" '",
        unsubscribed_at: nil,
        archived_at: nil,
        category: %AiEmailSorter.EmailSorter.Category{id: 1, name: "Work", description: "Work-related emails", user_id: 1}
      }

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> [special_email] end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Should display email with escaped special characters
          assert has_element?(view, "h4", "Email with &lt;script&gt;alert('xss')&lt;/script&gt;")
        end
      end
    end
  end

  describe "event handling" do
    test "handles email selection events", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click on email checkbox
          view |> element("#email-1") |> render_click()

          # Should show selection state
          assert has_element?(view, "input[type=checkbox]")
        end
      end
    end

    test "handles category selection events", %{conn: conn} do
      conn = authenticated_conn(conn)

      with_mock Accounts, [
        get_user!: fn _id -> @test_user end
      ] do
        with_mock EmailSorter, [
          list_emails_for_user: fn _user -> @test_emails end,
          list_categories_for_user: fn _user -> @test_categories end,
          preload_categories: fn emails -> emails end,
          get_category!: fn _id -> Enum.at(@test_categories, 0) end,
          list_emails_for_category: fn _user, _category_id -> [Enum.at(@test_emails, 0)] end
        ] do
          {:ok, view, _html} = live(conn, ~p"/dashboard")

          # Click on Work category
          view |> element("button", "Work") |> render_click()

          # Should show filtered emails
          assert has_element?(view, "h4", "Test Email 1")
        end
      end
    end
  end
end
