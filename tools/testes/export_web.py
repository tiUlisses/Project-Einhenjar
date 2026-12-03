"""Abre a distribuição Web no Chrome com Selenium 4 e captura a primeira tela."""
import argparse
import functools
import http.server
import pathlib
import threading

from selenium import webdriver
from selenium.webdriver.support.ui import WebDriverWait


def jogo_aberto(driver):
    aviso = driver.execute_script("return document.querySelector('#status-notice')?.innerText")
    if aviso:
        raise RuntimeError(aviso)
    # O HTML do Godot 4.3 retira #status somente quando engine.startGame() resolve.
    return driver.execute_script(
        "return !document.querySelector('#status') && document.querySelector('#canvas')?.width > 0"
    )


def conferir(pasta, captura):
    opcoes = webdriver.ChromeOptions()
    for opcao in ("--headless=new", "--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
                  "--disable-dev-shm-usage", "--window-size=1280,800"):
        opcoes.add_argument(opcao)
    opcoes.set_capability("goog:loggingPrefs", {"browser": "ALL"})
    servir = functools.partial(http.server.SimpleHTTPRequestHandler, directory=pasta)
    with http.server.ThreadingHTTPServer(("127.0.0.1", 0), servir) as servidor:
        threading.Thread(target=servidor.serve_forever, daemon=True).start()
        with webdriver.Chrome(options=opcoes) as driver:
            driver.get(f"http://127.0.0.1:{servidor.server_port}/index.html")
            WebDriverWait(driver, 150).until(jogo_aberto)
            driver.execute_async_script("""
                const pronto = arguments[0];
                let quadros = 0;
                function desenhar() {
                    if (++quadros >= 20) pronto(); else requestAnimationFrame(desenhar);
                }
                requestAnimationFrame(desenhar);
            """)
            registro = driver.get_log("browser")
            for entrada in registro:
                texto = entrada["message"]
                if "SCRIPT ERROR:" in texto or "ERROR:" in texto or "RuntimeError:" in texto:
                    raise RuntimeError(texto)
            if not driver.save_screenshot(str(captura)):
                raise RuntimeError("Chrome não gravou a captura da exportação Web.")
        servidor.shutdown()


if __name__ == "__main__":
    argumentos = argparse.ArgumentParser(description=__doc__)
    argumentos.add_argument("pasta", type=pathlib.Path)
    argumentos.add_argument("captura", type=pathlib.Path)
    dados = argumentos.parse_args()
    conferir(dados.pasta, dados.captura)
