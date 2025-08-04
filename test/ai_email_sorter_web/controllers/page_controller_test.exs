defmodule AiEmailSorterWeb.PageControllerTest do
  use AiEmailSorterWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "AI Email Sorter"
    assert html_response(conn, 200) =~ "Sign in with Google"
  end
end
