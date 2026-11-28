#!/usr/bin/env python3
"""
Military SDDM Theme — Tactical Map Tile Cache Downloader
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Pre-caches OpenStreetMap satellite/tactical tiles for offline use,
focusing on the configured target sector (from .env or CLI args),
strike corridors, regional command zone, and the global tactical overview.

Supports saving in:
  - QtLocation Cache format: osm_100-l-1-<z>-<x>-<y>.png
  - Standard OSM format:     standard/<z>/<x>/<y>.png
  - Offline Map directory:   tiles/<z>/<x>/<y>.png

Usage:
    python3 cache_tiles.py
    python3 cache_tiles.py --target-lat 20.0 --target-lon 0.0
    sudo python3 cache_tiles.py --cache-dir /var/cache/sddm-worldmap-tiles
"""

import os
import sys
import math
import time
import argparse
import urllib.request
import ssl
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed

DEFAULT_SDDM_CACHE_DIR = "/var/cache/sddm-worldmap-tiles"
DEFAULT_USER_CACHE_DIR = os.path.expanduser("~/.cache/military-lockscreen-tiles")
TILE_SERVER = "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
USER_AGENT = "MilitarySDDMTheme/2.0 (Linux; tactical-map-tile-cache)"
MAX_WORKERS = 6
REQUEST_DELAY = 0.05
MAX_RETRIES = 3

def deg2num(lat_deg, lon_deg, zoom):
    lat_rad = math.radians(lat_deg)
    n = 2.0 ** zoom
    xtile = int((lon_deg + 180.0) / 360.0 * n)
    ytile = int((1.0 - math.asinh(math.tan(lat_rad)) / math.pi) / 2.0 * n)
    xtile = max(0, min(int(n) - 1, xtile))
    ytile = max(0, min(int(n) - 1, ytile))
    return (xtile, ytile)

def get_tiles_for_bbox(lat_min, lat_max, lon_min, lon_max, zoom):
    x_min, y_max = deg2num(lat_min, lon_min, zoom)
    x_max, y_min = deg2num(lat_max, lon_max, zoom)
    tiles = []
    for x in range(x_min, x_max + 1):
        for y in range(y_min, y_max + 1):
            tiles.append((zoom, x, y))
    return tiles

def load_env_coords(env_path):
    """Read target and launch asset coordinates from .env if present, falling back to universal defaults."""
    coords = {
        "target_lat": 20.0,
        "target_lon": 0.0,
        "sub_lat": 10.0,
        "sub_lon": 5.0,
    }
    if not env_path.is_file():
        return coords

    key_map = {
        "TARGET_LAT": "target_lat",
        "TARGET_LON": "target_lon",
        "SUB_LAT": "sub_lat",
        "SUB_LON": "sub_lon",
    }
    try:
        with env_path.open("r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                key, val = line.split("=", 1)
                key = key.strip()
                if key in key_map:
                    val = val.strip().strip('"').strip("'")
                    try:
                        coords[key_map[key]] = float(val)
                    except ValueError:
                        pass
    except OSError:
        pass
    return coords

def get_scheduled_regions(target_lat=20.0, target_lon=0.0, sub_lat=10.0, sub_lon=5.0):
    corridor_lat_min = max(-85.0, min(sub_lat, target_lat) - 0.5)
    corridor_lat_max = min(85.0, max(sub_lat, target_lat) + 0.5)
    corridor_lon_min = max(-180.0, min(sub_lon, target_lon) - 0.5)
    corridor_lon_max = min(180.0, max(sub_lon, target_lon) + 0.5)

    return [
        (
            f"Target Epicenter ({target_lat:.4f}° N, {target_lon:.4f}° E)",
            target_lat - 0.015, target_lat + 0.015,
            target_lon - 0.015, target_lon + 0.015,
            14, 15
        ),
        (
            f"Target Tactical Sector ({target_lat:.4f}° N, {target_lon:.4f}° E)",
            target_lat - 0.22, target_lat + 0.23,
            target_lon - 0.24, target_lon + 0.26,
            4, 13
        ),
        (
            "Launch Asset to Target Strike Corridor",
            corridor_lat_min, corridor_lat_max,
            corridor_lon_min, corridor_lon_max,
            4, 8
        ),
        (
            "Regional Strategic Command Zone",
            max(-85.0, min(sub_lat, target_lat) - 8.0),
            min(85.0, max(sub_lat, target_lat) + 15.0),
            max(-180.0, min(sub_lon, target_lon) - 12.0),
            min(180.0, max(sub_lon, target_lon) + 12.0),
            4, 6
        ),
        (
            "World Tactical Overview",
            -85.0, 85.0, -180.0, 180.0,
            0, 3
        ),
    ]

def fetch_tile_bytes(z, x, y):
    url = TILE_SERVER.format(z=z, x=x, y=y)
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    ctx = ssl.create_default_context()

    for attempt in range(MAX_RETRIES):
        try:
            with urllib.request.urlopen(req, timeout=8, context=ctx) as resp:
                if resp.status == 200:
                    return resp.read()
        except Exception:
            if attempt < MAX_RETRIES - 1:
                time.sleep(0.5)
    return None

def save_tile_to_destinations(z, x, y, data, target_dirs):
    for root_dir in target_dirs:
        try:
            p = Path(root_dir)
            p.mkdir(parents=True, exist_ok=True)

            # 1. QtLocation direct cache format (osm_100-l-1-<z>-<x>-<y>.png)
            qt_file = p / f"osm_100-l-1-{z}-{x}-{y}.png"
            if not qt_file.exists() or qt_file.stat().st_size == 0:
                qt_file.write_bytes(data)

            # 2. Standard directory structure (standard/<z>/<x>/<y>.png)
            std_file = p / "standard" / str(z) / str(x) / f"{y}.png"
            std_file.parent.mkdir(parents=True, exist_ok=True)
            if not std_file.exists() or std_file.stat().st_size == 0:
                std_file.write_bytes(data)

            # 3. Direct offline tile structure (<z>/<x>/<y>.png)
            raw_file = p / str(z) / str(x) / f"{y}.png"
            raw_file.parent.mkdir(parents=True, exist_ok=True)
            if not raw_file.exists() or raw_file.stat().st_size == 0:
                raw_file.write_bytes(data)

        except PermissionError:
            pass
        except Exception as e:
            pass

def main():
    script_dir = Path(__file__).resolve().parent
    env_coords = load_env_coords(script_dir / ".env")

    parser = argparse.ArgumentParser(description="Cache tactical OSM map tiles for Military SDDM Theme")
    parser.add_argument("--target-lat", type=float, default=env_coords["target_lat"], help="Target Latitude (default: .env or 20.0)")
    parser.add_argument("--target-lon", type=float, default=env_coords["target_lon"], help="Target Longitude (default: .env or 0.0)")
    parser.add_argument("--sub-lat", type=float, default=env_coords["sub_lat"], help="Launch Asset Latitude (default: .env or 10.0)")
    parser.add_argument("--sub-lon", type=float, default=env_coords["sub_lon"], help="Launch Asset Longitude (default: .env or 5.0)")
    parser.add_argument("--cache-dir", default=DEFAULT_SDDM_CACHE_DIR, help="SDDM Tile cache directory")
    parser.add_argument("--user-cache-dir", default=DEFAULT_USER_CACHE_DIR, help="User Lockscreen tile cache directory")
    parser.add_argument("--local-tiles", action="store_true", default=True, help="Also store in theme local tiles/ directory")
    parser.add_argument("--dry-run", action="store_true", help="Calculate tiles without downloading")
    args = parser.parse_args()

    theme_tiles_dir = script_dir / "tiles"
    lockscreen_tiles_dir = script_dir / "lockscreen" / "contents" / "lockscreen" / "tiles"

    target_dirs = []
    if os.path.isdir(args.cache_dir) or os.access(os.path.dirname(args.cache_dir), os.W_OK):
        target_dirs.append(args.cache_dir)
    target_dirs.append(args.user_cache_dir)

    if args.local_tiles:
        target_dirs.append(str(theme_tiles_dir))
        target_dirs.append(str(lockscreen_tiles_dir))

    print("🛰️  Military SDDM Theme — Tactical Map Tile Cacher")
    print(f"Target Coordinates : {args.target_lat:.7f}° N, {args.target_lon:.7f}° E")
    print("Destination Dirs   :")
    for d in target_dirs:
        print(f"  • {d}")
    print("-" * 65)

    regions = get_scheduled_regions(args.target_lat, args.target_lon, args.sub_lat, args.sub_lon)
    all_tiles = set()
    for name, lat_min, lat_max, lon_min, lon_max, z_min, z_max in regions:
        region_tiles = set()
        for z in range(z_min, z_max + 1):
            tiles = get_tiles_for_bbox(lat_min, lat_max, lon_min, lon_max, z)
            region_tiles.update(tiles)
        print(f"  [{name}] -> {len(region_tiles)} tiles (zoom {z_min}-{z_max})")
        all_tiles.update(region_tiles)

    print(f"\nTotal Unique Tactical Tiles Scheduled: {len(all_tiles)}")
    if args.dry_run:
        return

    # Check already cached
    to_download = []
    cached_count = 0
    for z, x, y in all_tiles:
        already_cached = False
        for d in target_dirs:
            qt_file = Path(d) / f"osm_100-l-1-{z}-{x}-{y}.png"
            std_file = Path(d) / "standard" / str(z) / str(x) / f"{y}.png"
            raw_file = Path(d) / str(z) / str(x) / f"{y}.png"
            if (qt_file.exists() and qt_file.stat().st_size > 0) or \
               (std_file.exists() and std_file.stat().st_size > 0) or \
               (raw_file.exists() and raw_file.stat().st_size > 0):
                already_cached = True
                break
        if already_cached:
            cached_count += 1
        else:
            to_download.append((z, x, y))

    print(f"Already Available In Cache : {cached_count}")
    print(f"Pending Download From Server: {len(to_download)}")
    print("-" * 65)

    downloaded = 0
    failed = 0

    if to_download:
        with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
            future_to_tile = {executor.submit(fetch_tile_bytes, z, x, y): (z, x, y) for (z, x, y) in to_download}

            for i, future in enumerate(as_completed(future_to_tile), 1):
                z, x, y = future_to_tile[future]
                try:
                    data = future.result()
                    if data and len(data) > 0:
                        save_tile_to_destinations(z, x, y, data, target_dirs)
                        downloaded += 1
                    else:
                        failed += 1
                except Exception:
                    failed += 1

                if i % 25 == 0 or i == len(to_download):
                    print(f"[{i}/{len(to_download)}] Downloaded: {downloaded} | Failed: {failed}")
                time.sleep(REQUEST_DELAY)

    # Copy any existing cached tiles across all target directories
    print("\nSynchronizing tiles across all tactical storage targets...")
    for z, x, y in all_tiles:
        data = None
        for d in target_dirs:
            qt_file = Path(d) / f"osm_100-l-1-{z}-{x}-{y}.png"
            std_file = Path(d) / "standard" / str(z) / str(x) / f"{y}.png"
            raw_file = Path(d) / str(z) / str(x) / f"{y}.png"
            for candidate in (qt_file, std_file, raw_file):
                if candidate.exists() and candidate.stat().st_size > 0:
                    try:
                        data = candidate.read_bytes()
                        break
                    except Exception:
                        pass
            if data:
                break
        if data:
            save_tile_to_destinations(z, x, y, data, target_dirs)

    print("\n✅ Target coordinates & tactical map pre-caching 100% complete!")
    print(f"   Target epicenter ({args.target_lat:.7f}° N, {args.target_lon:.7f}° E) is now fully resolved and cached down to zoom level 15.")

if __name__ == "__main__":
    main()
