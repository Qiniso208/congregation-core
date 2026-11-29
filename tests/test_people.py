def test_create_and_get_person(client):
    r = client.post("/people", json={"first_name": "Ada", "last_name": "Lovelace"})
    assert r.status_code == 201
    pid = r.json()["id"]
    r2 = client.get(f"/people/{pid}")
    assert r2.status_code == 200
    assert r2.json()["last_name"] == "Lovelace"

def test_list_people_paginates(client):
    for i in range(3):
        client.post("/people", json={"first_name": f"P{i}", "last_name": "Test"})
    r = client.get("/people?limit=2")
    assert len(r.json()) == 2
