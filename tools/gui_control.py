#!/usr/bin/env python3
"""
GUI Control Tool for Godot Engine Automation
Provides screenshot capture and click/key injection for Godot game windows.
"""
import sys
import os
import time
import argparse
import base64
from pathlib import Path

try:
    import pyautogui
    import pygetwindow as gw
    from PIL import Image, ImageGrab
    import ctypes
    from ctypes import wintypes
except ImportError as e:
    print(f"Missing dependency: {e}")
    print("Install with: pip install pyautogui pygetwindow pillow")
    sys.exit(1)

# Windows API constants
user32 = ctypes.windll.user32
gdi32 = ctypes.windll.gdi32
PrintWindow = user32.PrintWindow
GetClientRect = user32.GetClientRect
GetWindowRect = user32.GetWindowRect
GetForegroundWindow = user32.GetForegroundWindow
SetForegroundWindow = user32.SetForegroundWindow
IsIconic = user32.IsIconic
ShowWindow = user32.ShowWindow
SW_RESTORE = 9

PW_RENDERFULLCONTENT = 0x00000002

# Define BITMAP structure for GetObjectW
class BITMAP(ctypes.Structure):
    _fields_ = [
        ("bmType", wintypes.LONG),
        ("bmWidth", wintypes.LONG),
        ("bmHeight", wintypes.LONG),
        ("bmWidthBytes", wintypes.LONG),
        ("bmPlanes", wintypes.WORD),
        ("bmBitsPixel", wintypes.WORD),
        ("bmBits", wintypes.LPVOID),
    ]

class RECT(ctypes.Structure):
    _fields_ = [
        ("left", ctypes.c_long),
        ("top", ctypes.c_long),
        ("right", ctypes.c_long),
        ("bottom", ctypes.c_long),
    ]

def find_godot_window(title_contains="Angelix"):
    """Find Godot game window by title."""
    windows = gw.getAllWindows()
    for win in windows:
        if title_contains.lower() in win.title.lower():
            return win
    # Fallback: any Godot window
    for win in windows:
        if "godot" in win.title.lower() or "angelix" in win.title.lower():
            return win
    return None

def get_window_client_rect(hwnd):
    """Get client area rectangle of window."""
    rect = RECT()
    GetClientRect(hwnd, ctypes.byref(rect))
    return rect

def get_window_rect(hwnd):
    """Get full window rectangle."""
    rect = RECT()
    GetWindowRect(hwnd, ctypes.byref(rect))
    return rect

def capture_window_client(hwnd, max_width=0):
    """Capture window client area using PrintWindow."""
    rect = get_window_client_rect(hwnd)
    width = rect.right - rect.left
    height = rect.bottom - rect.top
    
    if width <= 0 or height <= 0:
        return None, "Invalid window dimensions"
    
    # Create compatible DC and bitmap
    hwnd_dc = ctypes.windll.user32.GetDC(hwnd)
    mem_dc = gdi32.CreateCompatibleDC(hwnd_dc)
    bitmap = gdi32.CreateCompatibleBitmap(hwnd_dc, width, height)
    old_bitmap = gdi32.SelectObject(mem_dc, bitmap)
    
    # Capture using PrintWindow with PW_RENDERFULLCONTENT
    result = PrintWindow(hwnd, mem_dc, PW_RENDERFULLCONTENT)
    
    # Get bitmap bits
    bmp = BITMAP()
    gdi32.GetObjectW(bitmap, ctypes.sizeof(BITMAP), ctypes.byref(bmp))
    
    # Get bitmap bits
    bmp_bits = ctypes.create_string_buffer(width * height * 4)
    gdi32.GetBitmapBits(bitmap, width * height * 4, bmp_bits)
    
    # Create PIL image
    img = Image.frombuffer('RGBA', (width, height), bmp_bits, 'raw', 'BGRA', 0, 1)
    img = img.convert('RGB')
    
    # Cleanup
    gdi32.SelectObject(mem_dc, old_bitmap)
    gdi32.DeleteObject(bitmap)
    gdi32.DeleteDC(mem_dc)
    user32.ReleaseDC(hwnd, hwnd_dc)
    
    # Resize if needed
    if max_width > 0 and img.width > max_width:
        scale = max_width / img.width
        new_height = int(img.height * scale)
        img = img.resize((max_width, new_height), Image.LANCZOS)
    
    return img, None

def capture_window_simple(window, max_width=0):
    """Simple capture using PIL ImageGrab (fallback)."""
    try:
        if window.isMinimized:
            window.restore()
        window.activate()
        time.sleep(0.2)
        
        # Get window position
        left, top, right, bottom = window.left, window.top, window.right, window.bottom
        img = ImageGrab.grab(bbox=(left, top, right, bottom))
        
        if max_width > 0 and img.width > max_width:
            scale = max_width / img.width
            new_height = int(img.height * scale)
            img = img.resize((max_width, new_height), Image.LANCZOS)
        
        return img, None
    except Exception as e:
        return None, str(e)

def click_at(x, y):
    """Click at absolute screen coordinates."""
    pyautogui.click(x, y)
    return True

def key_press(key):
    """Press a key."""
    pyautogui.press(key)
    return True

def find_and_activate_godot(title_contains="Angelix"):
    """Find Godot window and bring to foreground."""
    win = find_godot_window(title_contains)
    if not win:
        return None, "Godot window not found"
    
    if win.isMinimized:
        win.restore()
    win.activate()
    time.sleep(0.3)
    return win, None

def screenshot(output_path, title_contains="Angelix", max_width=1024):
    """Capture Godot window screenshot."""
    win, err = find_and_activate_godot(title_contains)
    if err:
        return False, err
    
    hwnd = win._hWnd
    
    # Try PrintWindow first (captures even if behind other windows)
    img, err = capture_window_client(win._hWnd, max_width=1024)
    if err or img is None:
        # Fallback to ImageGrab
        img, err = capture_window_simple(win, max_width=1024)
        if err or img is None:
            return False, f"Capture failed: {err}"
    
    # Save
    img.save(output_path)
    return True, f"Saved {output_path} ({img.width}x{img.height})"

def main():
    parser = argparse.ArgumentParser(description="GUI Control for Godot")
    subparsers = parser.add_subparsers(dest='command', required=True)
    
    # Screenshot command
    ss_parser = subparsers.add_parser('screenshot', help='Capture Godot window screenshot')
    ss_parser.add_argument('output', help='Output PNG path')
    ss_parser.add_argument('--title', default='Angelix', help='Window title contains')
    ss_parser.add_argument('--max-width', type=int, default=1024, help='Max width')
    
    # Click command
    click_parser = subparsers.add_parser('click', help='Click at coordinates')
    click_parser.add_argument('x', type=int, help='X coordinate')
    click_parser.add_argument('y', type=int, help='Y coordinate')
    
    # Key command
    key_parser = subparsers.add_parser('key', help='Press a key')
    key_parser.add_argument('key', help='Key name (space, enter, escape, etc.)')
    
    args = parser.parse_args()
    
    if args.command == 'screenshot':
        success, msg = screenshot(args.output, args.title, args.max_width)
        print(msg)
        sys.exit(0 if success else 1)
    elif args.command == 'click':
        click_at(args.x, args.y)
        print(f"Clicked at ({args.x}, {args.y})")
    elif args.command == 'key':
        key_press(args.key)
        print(f"Pressed key: {args.key}")

if __name__ == '__main__':
    main()