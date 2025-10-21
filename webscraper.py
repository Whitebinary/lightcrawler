#!/usr/bin/env python3
"""
Webscraper mit SKU-Verwaltung
Schritt 1: URL-Abfrage, SKU-Generierung und Website-Öffnung
"""

import requests
from urllib.parse import urlparse
import re


class WebScraper:
    def __init__(self):
        self.url = None
        self.sku_prefix = None
        self.sku_counter = 1
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
        })

    def get_user_input(self):
        """Holt URL und SKU-Prefix vom Benutzer"""
        print("\n=== Webscraper Konfiguration ===\n")

        # URL-Abfrage
        while True:
            url = input("Bitte gib die URL ein (z.B. https://example.com): ").strip()
            if self.validate_url(url):
                self.url = url
                break
            else:
                print("Ungültige URL! Bitte versuche es erneut.")

        # SKU-Prefix-Abfrage
        sku_input = input("Bitte gib den SKU-Prefix ein (Standard: T): ").strip()
        self.sku_prefix = sku_input if sku_input else "T"

        print(f"\n✓ URL gesetzt: {self.url}")
        print(f"✓ SKU-Prefix gesetzt: {self.sku_prefix}")

    def validate_url(self, url):
        """Validiert die eingegebene URL"""
        try:
            result = urlparse(url)
            return all([result.scheme, result.netloc])
        except:
            return False

    def generate_sku(self, variant=None):
        """
        Generiert SKU-Nummern

        Beispiele:
        - generate_sku() -> T-001
        - generate_sku(1) -> T-0011
        - generate_sku(2) -> T-0012
        """
        base_sku = f"{self.sku_prefix}-{self.sku_counter:03d}"

        if variant is not None:
            return f"{base_sku}{variant}"

        return base_sku

    def increment_sku(self):
        """Erhöht den SKU-Counter"""
        self.sku_counter += 1

    def open_website(self):
        """Öffnet die Website und gibt Informationen zurück"""
        print(f"\n=== Öffne Website: {self.url} ===\n")

        try:
            response = self.session.get(self.url, timeout=10)
            response.raise_for_status()

            print(f"✓ Status Code: {response.status_code}")
            print(f"✓ Content-Type: {response.headers.get('content-type', 'N/A')}")
            print(f"✓ Content-Length: {len(response.content)} bytes")
            print(f"✓ Encoding: {response.encoding}")

            return response

        except requests.exceptions.RequestException as e:
            print(f"✗ Fehler beim Öffnen der Website: {e}")
            return None

    def demo_sku_generation(self):
        """Demonstriert die SKU-Generierung"""
        print("\n=== SKU-Generierung Demo ===\n")

        # Hauptprodukte
        print("Hauptprodukte:")
        for i in range(3):
            sku = self.generate_sku()
            print(f"  - {sku}")
            self.increment_sku()

        # Zurück zu T-001 für Varianten
        self.sku_counter = 1

        # Varianten von T-001
        print("\nVarianten von T-001:")
        for variant in range(1, 3):
            sku_variant = self.generate_sku(variant)
            print(f"  - {sku_variant}")

        # Zurücksetzen
        self.sku_counter = 1

    def run(self):
        """Hauptfunktion"""
        self.get_user_input()
        self.demo_sku_generation()
        self.open_website()


def main():
    scraper = WebScraper()
    scraper.run()


if __name__ == "__main__":
    main()
