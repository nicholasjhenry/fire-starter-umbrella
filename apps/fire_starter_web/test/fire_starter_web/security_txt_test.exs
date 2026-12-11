defmodule FireStarterWeb.SecurityTxtTest do
  use FireStarterWeb.ConnCase, async: true

  describe "GET /.well-known/security.txt" do
    test "serves the required fields as plain text", %{conn: conn} do
      conn = get(conn, ~p"/.well-known/security.txt")

      body = response(conn, 200)
      assert response_content_type(conn, :text) =~ "text/plain"
      assert body =~ ~r/^Contact: \S+$/m
      assert body =~ ~r/^Expires: \S+$/m
    end

    test "has not expired", %{conn: conn} do
      body = conn |> get(~p"/.well-known/security.txt") |> response(200)

      [_line, expires] = Regex.run(~r/^Expires: (\S+)$/m, body)
      {:ok, expires_at, 0} = DateTime.from_iso8601(expires)

      assert DateTime.after?(expires_at, DateTime.utc_now()),
             "security.txt expired at #{expires}. Update its Expires field."
    end
  end
end
