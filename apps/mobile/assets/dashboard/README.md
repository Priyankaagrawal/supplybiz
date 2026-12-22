# Customer dashboard artwork (T-198)

Project-bound final assets generated using the built-in image_gen tool, with the
user-supplied Customer dashboard screenshot as the visual reference:

- products.png: transparent 1536 x 1024 atlas; eight objects in four columns/two rows.
- shopper.png: transparent 1206 x 1305 orange-shirt shopper photo-style cutout.

Original individual source images were not available among the attachments. These
are close visual recreations, not extracted originals. No remote stock URLs or generic
placeholder images are used. Native Flutter painting supplies the brand, banner waves,
text, controls and More Services icon; atlas source rectangles are painted at runtime.

Prompt set (descriptions of the generation/edit instructions):
1. Recreate the eight reference objects on transparency in a strict four-by-two
   atlas: milk bottle and glass, cheese wedges, blue water can, steel tiffin,
   blue washing machine, orange grocery basket, orange delivery scooter, and
   paper grocery bag with vegetables, milk and bread. Match reference angles,
   orange/peach palette, realistic illustration style and clean isolated silhouettes.
   No tile backgrounds, labels or interface elements; keep every object separate.
2. Recreate the reference promotional shopper: smiling young South Asian woman,
   long dark hair, orange short-sleeved shirt, looking at and holding a smartphone,
   waist-up composition with clean transparent background. Match pose, lighting,
   framing and reference photographic appearance; no banner text or background.
3. Edit the atlas to remove the background and preserve all eight isolated objects,
   layout, colors and details; output with transparent alpha.

Finals were copied from the tool output into this folder. No Python/image-library
editing was used. Transparency/bounds were inspected read-only. The atlas is cropped
only by Flutter drawImageRect when rendering each category or delivery fallback.
