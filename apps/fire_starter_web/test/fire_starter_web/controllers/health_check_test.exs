defmodule FireStarterWeb.HealthCheckTest do
  use FireStarterWeb.ConnCase, async: true

  describe "GET /health" do
    test "responds ok", %{conn: conn} do
      conn = get(conn, ~p"/health")

      assert response(conn, 200) == "ok"
    end

    test "responds ok to a client that does not accept HTML", %{conn: conn} do
      conn =
        conn
        |> put_req_header("accept", "application/json")
        |> get(~p"/health")

      assert response(conn, 200) == "ok"
    end
  end
end
