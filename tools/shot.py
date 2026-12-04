from playwright.sync_api import sync_playwright
import time
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
    pg = b.new_page(viewport={'width': 390, 'height': 800}, device_scale_factor=2)
    def load():
        pg.goto('http://localhost:8099/')
        time.sleep(6)
    load(); pg.screenshot(path='shots/1-home.png')
    pg.mouse.click(195, 235); time.sleep(3); pg.screenshot(path='shots/2-chemicals.png')
    pg.mouse.click(195, 300); time.sleep(3); pg.screenshot(path='shots/3-product.png')
    load(); pg.mouse.click(195, 342); time.sleep(3); pg.screenshot(path='shots/4-safety.png')
    b.close()
