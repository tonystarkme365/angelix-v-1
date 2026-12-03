#!/usr/bin/env python3
"""
Angelix 2.0 - Autonomous 2D Game Asset Generator
Generates custom illustrations, character sprites, parallax backgrounds via:
1. Local Pinokio image endpoints (Flux/SDXL)
2. Keyless web endpoint: https://image.pollinations.ai/prompt/<URL_ENCODED_PROMPT>
3. Procedural Pillow fallback (rounded rects, gradients, simple icons)

Outputs to assets/art/ with transparency support.
"""

import os
import sys
import json
import base64
import hashlib
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Optional, Tuple, List
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageEnhance
import io

# Configuration
ASSETS_DIR = Path(__file__).parent.parent / "assets"
ART_DIR = ASSETS_DIR / "art"
ICONS_DIR = ASSETS_DIR / "icons"
FONTS_DIR = ASSETS_DIR / "fonts"

# Pollinations.ai endpoint (keyless, free)
POLLINATIONS_BASE = "https://image.pollinations.ai/prompt/"

# Angel character design prompts
ANGEL_PROMPTS = {
    "portrait": "anime angel girl, soft pastel colors, gentle smile, large expressive eyes, white hair with pink highlights, golden halo, feathered wings, wearing white and pink dress, soft lighting, high quality illustration, transparent background",
    "portrait_happy": "anime angel girl, beaming happy smile, sparkling eyes, white hair with pink highlights, golden halo, feathered wings, white pink dress, joyful expression, soft pastel colors, transparent background",
    "portrait_excited": "anime angel girl, excited expression, wide eyes, open mouth laughing, white hair pink highlights, golden halo, wings spread, dynamic pose, sparkles around, transparent background",
    "portrait_greeting": "anime angel girl, friendly wave, gentle smile, white hair pink highlights, golden halo, wings folded, welcoming gesture, warm lighting, transparent background",
    "portrait_thinking": "anime angel girl, thoughtful expression, finger on chin, looking up, white hair pink highlights, golden halo, wings relaxed, soft pastel, transparent background",
    "portrait_listening": "anime angel girl, attentive listening pose, head tilted, gentle smile, white hair pink highlights, golden halo, wings slightly spread, transparent background",
    "portrait_speaking": "anime angel girl, speaking expression, mouth open, animated gesture, white hair pink highlights, golden halo, wings spread, magical sparkles, transparent background",
    "portrait_sad": "anime angel girl, gentle sad expression, downturned eyes, white hair pink highlights, golden halo dim, wings drooping, soft blue-pink palette, transparent background",
    "portrait_sleep": "anime angel girl, peaceful sleeping, eyes closed, white hair pink highlights, golden halo, wings wrapped around like blanket, dreamy pastel colors, transparent background",
}

UI_PROMPTS = {
    "btn_normal": "UI button, rounded rectangle, soft pink gradient #f2769d to #ffb67a, subtle shadow, 300x80, transparent background",
    "btn_hover": "UI button hover state, brighter pink gradient, subtle glow, 300x80, transparent background",
    "btn_pressed": "UI button pressed state, darker pink gradient, inset shadow, 300x80, transparent background",
    "panel_card": "UI card panel, rounded corners radius 24, cream color #fffaf5, subtle shadow, 400x200, transparent background",
    "panel_hero": "Hero panel background, rounded corners radius 30, warm cream #fffaf5, soft gradient, 800x300, transparent background",
    "star_icon": "Sparkle star icon, gold color, 48x48, transparent background",
    "check_icon": "Checkmark icon, green color, 48x48, transparent background",
    "arrow_icon": "Right arrow icon, purple color, 48x48, transparent background",
    "home_icon": "Home house icon, purple color, 48x48, transparent background",
    "play_icon": "Play triangle icon, pink color, 48x48, transparent background",
}

BACKGROUND_PROMPTS = {
    "bg_main": "Parallax background layer 1, soft pastel clouds, dreamy sky, pink purple gradient, seamless horizontal, 1920x1080",
    "bg_mid": "Parallax background layer 2, floating islands with trees, soft focus, pastel colors, seamless horizontal, 1920x1080",
    "bg_far": "Parallax background layer 3, distant mountains, very soft, pale colors, seamless horizontal, 1920x1080",
}


class AssetGenerator:
    def __init__(self):
        ART_DIR.mkdir(parents=True, exist_ok=True)
        ICONS_DIR.mkdir(parents=True, exist_ok=True)
        FONTS_DIR.mkdir(parents=True, exist_ok=True)
        self.session = None
    
    def _get_cache_path(self, prompt: str, size: Tuple[int, int]) -> Path:
        """Generate deterministic cache filename from prompt and size."""
        key = f"{prompt}_{size[0]}x{size[1]}"
        hash_suffix = hashlib.md5(key.encode()).hexdigest()[:8]
        safe_prompt = "".join(c for c in prompt[:30] if c.isalnum() or c in " _-").strip().replace(" ", "_")
        return ART_DIR / f"{safe_prompt}_{hash_suffix}.png"
    
    def _download_image(self, url: str, dest: Path) -> bool:
        """Download image from URL with error handling."""
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'Angelix/2.0'})
            with urllib.request.urlopen(req, timeout=30) as response:
                data = response.read()
            img = Image.open(io.BytesIO(data))
            if img.mode != 'RGBA':
                img = img.convert('RGBA')
            img.save(dest, 'PNG')
            return True
        except Exception as e:
            print(f"  Download failed: {e}")
            return False
    
    def _generate_via_pollinations(self, prompt: str, size: Tuple[int, int], dest: Path) -> bool:
        """Generate image via Pollinations.ai."""
        encoded_prompt = urllib.parse.quote(prompt)
        url = f"{POLLINATIONS_BASE}{encoded_prompt}?width={size[0]}&height={size[1]}&nologo=true&transparent=true&enhance=true"
        print(f"  Generating via Pollinations: {prompt[:50]}...")
        return self._download_image(url, dest)
    
    def _procedural_button(self, size: Tuple[int, int], color: str, state: str, dest: Path):
        """Generate procedural button with Pillow."""
        w, h = size
        img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        
        # Parse color
        if color.startswith('#'):
            r = int(color[1:3], 16)
            g = int(color[3:5], 16)
            b = int(color[5:7], 16)
            base_color = (r, g, b, 255)
        else:
            base_color = (242, 118, 157, 255)  # Default pink
        
        radius = 24
        
        if state == "hover":
            # Brighter with glow - create glow separately then composite
            color = tuple(min(255, c + 30) for c in base_color[:3]) + (255,)
            # Create glow on a larger canvas
            glow_size = (w + 20, h + 20)
            glow = Image.new('RGBA', glow_size, (0, 0, 0, 0))
            glow_draw = ImageDraw.Draw(glow)
            glow_draw.rounded_rectangle([10, 10, w + 10, h + 10], radius=radius, fill=(*color[:3], 60))
            glow = glow.filter(ImageFilter.GaussianBlur(8))
            # Crop glow to match img size and composite
            glow = glow.crop((10, 10, w + 10, h + 10))
            img = Image.alpha_composite(glow, img)
            draw = ImageDraw.Draw(img)
        elif state == "pressed":
            color = tuple(max(0, c - 30) for c in base_color[:3]) + (255,)
        else:
            color = base_color
        
        # Main button
        draw.rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, fill=color)
        
        # Highlight
        highlight = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        h_draw = ImageDraw.Draw(highlight)
        h_draw.rounded_rectangle([2, 2, w - 3, h // 2], radius=radius - 2, fill=(255, 255, 255, 40))
        img = Image.alpha_composite(img, highlight)
        
        img.save(dest, 'PNG')
    
    def _procedural_panel(self, size: Tuple[int, int], bg_color: str, radius: int, dest: Path):
        """Generate procedural panel."""
        w, h = size
        img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        
        if bg_color.startswith('#'):
            r = int(bg_color[1:3], 16)
            g = int(bg_color[3:5], 16)
            b = int(bg_color[5:7], 16)
            color = (r, g, b, 255)
        else:
            color = (255, 250, 245, 255)  # #fffaf5
        
        # Shadow
        shadow = Image.new('RGBA', (w + 10, h + 10), (0, 0, 0, 0))
        s_draw = ImageDraw.Draw(shadow)
        s_draw.rounded_rectangle([5, 5, w + 5, h + 5], radius=radius, fill=(71, 53, 83, 30))
        shadow = shadow.filter(ImageFilter.GaussianBlur(5))
        img = Image.alpha_composite(shadow.crop((5, 5, w + 5, h + 5)), img)
        draw = ImageDraw.Draw(img)
        
        # Panel
        draw.rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, fill=color)
        
        img.save(dest, 'PNG')
    
    def _procedural_icon(self, size: Tuple[int, int], icon_type: str, color: str, dest: Path):
        """Generate procedural icons."""
        w, h = size
        img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        
        if color.startswith('#'):
            r = int(color[1:3], 16)
            g = int(color[3:5], 16)
            b = int(color[5:7], 16)
            c = (r, g, b, 255)
        else:
            c = (242, 118, 157, 255)
        
        center = (w // 2, h // 2)
        r = min(w, h) // 3
        
        if icon_type == "star":
            # 5-pointed star
            points = []
            for i in range(10):
                angle = i * 36 - 90
                radius = r if i % 2 == 0 else r // 2
                x = center[0] + radius * __import__('math').cos(__import__('math').radians(angle))
                y = center[1] + radius * __import__('math').sin(__import__('math').radians(angle))
                points.append((x, y))
            draw.polygon(points, fill=c)
        
        elif icon_type == "check":
            # Checkmark
            draw.line([(w * 0.25, h * 0.5), (w * 0.45, h * 0.7), (w * 0.75, h * 0.3)], fill=c, width=4)
        
        elif icon_type == "arrow":
            # Right arrow
            points = [(w * 0.3, h * 0.2), (w * 0.7, h * 0.5), (w * 0.3, h * 0.8)]
            draw.polygon(points, fill=c)
        
        elif icon_type == "home":
            # House
            draw.polygon([(center[0], h * 0.2), (w * 0.8, h * 0.6), (w * 0.2, h * 0.6)], fill=c)
            draw.rectangle([w * 0.35, h * 0.6, w * 0.65, h * 0.85], fill=c)
        
        elif icon_type == "play":
            # Play triangle
            points = [(w * 0.35, h * 0.25), (w * 0.75, h * 0.5), (w * 0.35, h * 0.75)]
            draw.polygon(points, fill=c)
        
        img.save(dest, 'PNG')
    
    def _remove_background(self, img: Image.Image, threshold: int = 240) -> Image.Image:
        """Simple chroma-key/flood-fill background removal for near-white backgrounds."""
        if img.mode != 'RGBA':
            img = img.convert('RGBA')
        
        data = img.getdata()
        new_data = []
        for item in data:
            # Remove near-white pixels (common in AI generations)
            if item[0] > threshold and item[1] > threshold and item[2] > threshold:
                new_data.append((255, 255, 255, 0))
            else:
                new_data.append(item)
        img.putdata(new_data)
        return img
    
    def generate_angel_assets(self):
        """Generate all angel character assets."""
        print("\n=== Generating Angel Character Assets ===")
        
        # Main portrait - larger size for quality
        for name, prompt in ANGEL_PROMPTS.items():
            size = (1024, 1536) if name == "portrait" else (512, 512)
            dest = ART_DIR / f"angel_{name}.png"
            cache = self._get_cache_path(prompt, size)
            
            if cache.exists():
                print(f"  Using cached: {cache.name}")
                img = Image.open(cache)
                img.save(dest, 'PNG')
                continue
            
            success = self._generate_via_pollinations(prompt, size, dest)
            if success:
                # Post-process: remove background
                img = Image.open(dest)
                img = self._remove_background(img)
                img.save(dest, 'PNG')
                # Cache it
                img.save(cache, 'PNG')
            else:
                print(f"  WARNING: Failed to generate {name}, creating procedural fallback")
                self._procedural_fallback_angel(dest, name)
        
        print(f"  Generated {len(ANGEL_PROMPTS)} angel assets")
    
    def _procedural_fallback_angel(self, dest: Path, name: str):
        """Create a simple procedural angel as fallback."""
        w, h = 512, 512
        img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        
        # Simple angel silhouette with wings
        # Body
        draw.ellipse([w//2 - 60, h//2 - 20, w//2 + 60, h//2 + 100], fill=(255, 240, 245, 255))
        # Head
        draw.ellipse([w//2 - 50, h//2 - 100, w//2 + 50, h//2], fill=(255, 220, 230, 255))
        # Wings
        draw.ellipse([w//2 - 120, h//2 - 60, w//2 - 30, h//2 + 60], fill=(255, 255, 255, 200))
        draw.ellipse([w//2 + 30, h//2 - 60, w//2 + 120, h//2 + 60], fill=(255, 255, 255, 200))
        # Halo
        draw.ellipse([w//2 - 40, h//2 - 140, w//2 + 40, h//2 - 60], outline=(255, 215, 0, 255), width=4)
        
        img.save(dest, 'PNG')
    
    def generate_ui_assets(self):
        """Generate UI elements (buttons, panels, icons)."""
        print("\n=== Generating UI Assets ===")
        
        # Buttons
        for state in ["normal", "hover", "pressed"]:
            name = f"btn_{state}"
            dest = ART_DIR / f"ui_{name}.png"
            self._procedural_button((300, 80), "#f2769d", state, dest)
            print(f"  Generated ui_{name}.png")
        
        # Panels
        self._procedural_panel((400, 200), "#fffaf5", 24, ART_DIR / "ui_panel_card.png")
        print("  Generated ui_panel_card.png")
        
        self._procedural_panel((800, 300), "#fffaf5", 30, ART_DIR / "ui_panel_hero.png")
        print("  Generated ui_panel_hero.png")
        
        # Icons
        icons = [
            ("star", "#ffd700"), ("check", "#4caf50"), ("arrow", "#a78bfa"),
            ("home", "#a78bfa"), ("play", "#f2769d")
        ]
        for icon_type, color in icons:
            dest = ICONS_DIR / f"icon_{icon_type}.png"
            self._procedural_icon((48, 48), icon_type, color, dest)
            print(f"  Generated icon_{icon_type}.png")
    
    def generate_backgrounds(self):
        """Generate parallax background layers."""
        print("\n=== Generating Parallax Backgrounds ===")
        
        for name, prompt in BACKGROUND_PROMPTS.items():
            dest = ART_DIR / f"bg_{name}.png"
            size = (1920, 1080)
            cache = self._get_cache_path(prompt, size)
            
            if cache.exists():
                print(f"  Using cached: {cache.name}")
                img = Image.open(cache)
                img.save(dest, 'PNG')
                continue
            
            success = self._generate_via_pollinations(prompt, size, dest)
            if success:
                img = Image.open(dest)
                img.save(cache, 'PNG')
            else:
                print(f"  WARNING: Failed to generate {name}, creating procedural fallback")
                self._procedural_background(dest, name)
            
            print(f"  Generated bg_{name}.png")
    
    def _procedural_background(self, dest: Path, name: str):
        """Create procedural parallax background."""
        w, h = 1920, 1080
        img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        
        if name == "bg_main":
            # Sky gradient
            for y in range(h):
                t = y / h
                r = int(255 * (1 - t * 0.3) + 230 * t * 0.3)
                g = int(240 * (1 - t * 0.4) + 200 * t * 0.4)
                b = int(255 * (1 - t * 0.2) + 255 * t * 0.2)
                draw.line([(0, y), (w, y)], fill=(r, g, b, 255))
        
        elif name == "bg_mid":
            # Floating islands (semi-transparent)
            for i in range(5):
                x = (i * 400) % w
                y = 400 + (i * 100) % 300
                draw.ellipse([x, y, x + 300, y + 100], fill=(200, 220, 255, 100))
                draw.ellipse([x + 50, y - 30, x + 250, y + 50], fill=(150, 200, 255, 80))
        
        elif name == "bg_far":
            # Distant mountains
            for i in range(8):
                x = i * 250
                peak = 500 + (i * 50) % 200
                draw.polygon([(x, h), (x + 125, peak), (x + 250, h)], fill=(180, 200, 240, 60))
        
        img.save(dest, 'PNG')
    
    def generate_all(self):
        """Generate all assets."""
        print("=" * 50)
        print("ANGELIX 2.0 - ASSET GENERATION")
        print("=" * 50)
        
        self.generate_angel_assets()
        self.generate_ui_assets()
        self.generate_backgrounds()
        
        print("\n" + "=" * 50)
        print("ASSET GENERATION COMPLETE")
        print("=" * 50)
        self._print_summary()
    
    def _print_summary(self):
        """Print generated asset summary."""
        print("\nGenerated assets:")
        for d in [ART_DIR, ICONS_DIR]:
            if d.exists():
                for f in sorted(d.glob("*.png")):
                    img = Image.open(f)
                    print(f"  {f.relative_to(ASSETS_DIR.parent)}: {img.size[0]}x{img.size[1]} {img.mode}")


if __name__ == "__main__":
    generator = AssetGenerator()
    generator.generate_all()