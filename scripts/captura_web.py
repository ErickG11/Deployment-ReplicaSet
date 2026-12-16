from playwright.sync_api import sync_playwright
URL = "http://localhost:30300"
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1280, "height": 760})
    pg.goto(URL + "/login", wait_until="networkidle")
    pg.screenshot(path="evidencias/08-grafana-login.png")
    try:
        pg.fill("input[name='user']", "admin")
        pg.fill("input[name='password']", "admin")
        pg.click("button[type='submit']")
        pg.wait_for_timeout(4000)
        skip = pg.get_by_text("Skip")
        if skip.count():
            skip.first.click()
            pg.wait_for_timeout(4000)
        pg.screenshot(path="evidencias/09-grafana-inicio.png")
    except Exception as e:
        print("sin captura de inicio:", e)
    b.close()
