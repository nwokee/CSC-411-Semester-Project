const API_BASE = "http://localhost:3000";

const API = {
  async get(path) {
    const res = await fetch(`${API_BASE}${path}`, {
      headers: { "Accept": "application/json" }
    });
    return res.json();
  },

  async post(path, body) {
    const res = await fetch(`${API_BASE}${path}`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json"
      },
      body: JSON.stringify(body)
    });
    return res.json();
  },

  async patch(path, body) {
    const res = await fetch(`${API_BASE}${path}`, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json"
      },
      body: JSON.stringify(body)
    });
    return res.json();
  }
};
