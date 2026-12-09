-- Upgrade existing catalogs before deploying the rental pricing UI.
begin;

alter table public.morii_cameras
  drop constraint morii_cameras_family_check,
  add constraint morii_cameras_family_check check (family in ('IXY', 'IXUS', 'INSTAX')),
  add column brand text not null default 'CANON',
  add column prices jsonb check (jsonb_typeof(prices) = 'object'),
  add column popularity_rank integer check (popularity_rank > 0),
  add column film jsonb check (jsonb_typeof(film) = 'object');

-- Update the original catalog defaults while preserving owner descriptions and ordering.
update public.morii_cameras as camera
set prices = model.prices, popularity_rank = model.rank,
    note = case when camera.note = model.old_note then '' else camera.note end,
    sort_order = case when camera.sort_order = model.old_position then model.position else camera.sort_order end
from (values
  ('ixy-930', '{"oneDay":250,"twoDays":420,"threeDays":550,"extraDay":110}'::jsonb, 1, 'พากล้องตัวโปรดไปเก็บวันดี ๆ', 0, 0),
  ('ixy-920', '{"oneDay":220,"twoDays":360,"threeDays":490,"extraDay":100}'::jsonb, 4, 'กล้องหนึ่งตัว กับความทรงจำอีกมากมาย', 1, 1),
  ('ixy-910', '{"oneDay":220,"twoDays":360,"threeDays":490,"extraDay":100}'::jsonb, 7, 'เติมรูปใหม่ให้กับอัลบั้มของเธอ', 2, 2),
  ('ixy-900', '{"oneDay":220,"twoDays":360,"threeDays":490,"extraDay":100}'::jsonb, 6, 'ให้วันธรรมดามีรูปที่อยากเก็บไว้', 3, 3),
  ('ixy-31s', '{"oneDay":280,"twoDays":470,"threeDays":600,"extraDay":110}'::jsonb, 9, 'เลือกกล้องคู่ใจสำหรับทริปถัดไป', 4, 4),
  ('ixy-600f', '{"oneDay":220,"twoDays":360,"threeDays":490,"extraDay":100}'::jsonb, 11, 'เก็บโมเมนต์เล็ก ๆ ที่ไม่อยากลืม', 5, 5),
  ('ixy-510', '{"oneDay":250,"twoDays":420,"threeDays":550,"extraDay":110}'::jsonb, 5, 'เจอมุมที่ชอบ แล้วกดชัตเตอร์ได้เลย', 6, 6),
  ('ixus-95', '{"oneDay":190,"twoDays":320,"threeDays":440,"extraDay":100}'::jsonb, 8, 'อีกหนึ่งกล้องสำหรับวันของเธอ', 7, 8),
  ('ixus-105', '{"oneDay":200,"twoDays":340,"threeDays":450,"extraDay":100}'::jsonb, 2, 'พกความสุขกลับมาเป็นภาพถ่าย', 8, 9)
) as model (id, prices, rank, old_note, old_position, position)
where camera.id = model.id;

insert into public.morii_cameras (id, name, family, image, color, note, source, album_url, sort_order, brand, prices, popularity_rank, film) values
(E'ixus-80', E'Canon IXUS 80 IS', E'IXUS', E'assets/ixus-80.jpg', E'#e8e4dc', E'', E'https://global.canon/zh/c-museum/product/dcc554.html', E'https://drive.google.com/drive/folders/1ucwHNM2TbqXbn6qsDMjjV3ugqR6GA04b', 7, E'CANON', E'{"oneDay":200,"twoDays":340,"threeDays":450,"extraDay":100}'::jsonb, 3, null),
(E'instax-mini-12', E'Instax mini 12', E'INSTAX', E'assets/instax-mini-12.png', E'#efe2e7', E'', E'https://www.instax.com/mini_12/en/spec/', E'', 10, E'FUJIFILM', E'{"oneDay":150,"twoDays":230,"threeDays":290,"extraDay":50}'::jsonb, 10, E'{"name":"ฟิล์มโพลารอยด์","quantity":10,"price":300,"image":"assets/instax-mini-film.png"}'::jsonb)
on conflict (id) do nothing;

insert into public.morii_photos (id, camera_id, kind, src, thumbnail, alt, caption, credit, sort_order)
select additions.* from (values
(E'ixy-930-samples-47', E'ixy-930', E'samples', E'assets/gallery/ixy-930/8c1d0fab291ca296.webp', E'assets/gallery/ixy-930/8c1d0fab291ca296-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 47', E'ภาพที่ 47', E'', 46),
(E'ixy-930-samples-48', E'ixy-930', E'samples', E'assets/gallery/ixy-930/aa298e9f401966ce.webp', E'assets/gallery/ixy-930/aa298e9f401966ce-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 48', E'ภาพที่ 48', E'', 47),
(E'ixy-930-samples-49', E'ixy-930', E'samples', E'assets/gallery/ixy-930/9713efe6fc2649a9.webp', E'assets/gallery/ixy-930/9713efe6fc2649a9-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 49', E'ภาพที่ 49', E'', 48),
(E'ixy-930-samples-50', E'ixy-930', E'samples', E'assets/gallery/ixy-930/664cfd5cf4e54d72.webp', E'assets/gallery/ixy-930/664cfd5cf4e54d72-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 50', E'ภาพที่ 50', E'', 49),
(E'ixy-930-samples-51', E'ixy-930', E'samples', E'assets/gallery/ixy-930/f0e0b1d628c9f071.webp', E'assets/gallery/ixy-930/f0e0b1d628c9f071-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 51', E'ภาพที่ 51', E'', 50),
(E'ixy-930-samples-52', E'ixy-930', E'samples', E'assets/gallery/ixy-930/2a4091d155fea2cf.webp', E'assets/gallery/ixy-930/2a4091d155fea2cf-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 52', E'ภาพที่ 52', E'', 51),
(E'ixy-930-samples-53', E'ixy-930', E'samples', E'assets/gallery/ixy-930/dc701500ec62be5b.webp', E'assets/gallery/ixy-930/dc701500ec62be5b-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 53', E'ภาพที่ 53', E'', 52),
(E'ixy-930-samples-54', E'ixy-930', E'samples', E'assets/gallery/ixy-930/7a6844e25fc51904.webp', E'assets/gallery/ixy-930/7a6844e25fc51904-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 54', E'ภาพที่ 54', E'', 53),
(E'ixy-930-samples-55', E'ixy-930', E'samples', E'assets/gallery/ixy-930/bb6f227eea0faf74.webp', E'assets/gallery/ixy-930/bb6f227eea0faf74-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 55', E'ภาพที่ 55', E'', 54),
(E'ixy-930-samples-56', E'ixy-930', E'samples', E'assets/gallery/ixy-930/1c41ff982acdf5b9.webp', E'assets/gallery/ixy-930/1c41ff982acdf5b9-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 56', E'ภาพที่ 56', E'', 55),
(E'ixy-930-samples-57', E'ixy-930', E'samples', E'assets/gallery/ixy-930/6d7bb89d13ebbc78.webp', E'assets/gallery/ixy-930/6d7bb89d13ebbc78-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 57', E'ภาพที่ 57', E'', 56),
(E'ixy-930-samples-58', E'ixy-930', E'samples', E'assets/gallery/ixy-930/c9194822bbcdd6fe.webp', E'assets/gallery/ixy-930/c9194822bbcdd6fe-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 58', E'ภาพที่ 58', E'', 57),
(E'ixy-930-samples-59', E'ixy-930', E'samples', E'assets/gallery/ixy-930/e9b9763723c52cfe.webp', E'assets/gallery/ixy-930/e9b9763723c52cfe-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 59', E'ภาพที่ 59', E'', 58),
(E'ixy-930-samples-60', E'ixy-930', E'samples', E'assets/gallery/ixy-930/1caebafccfc47120.webp', E'assets/gallery/ixy-930/1caebafccfc47120-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 60', E'ภาพที่ 60', E'', 59),
(E'ixy-930-samples-61', E'ixy-930', E'samples', E'assets/gallery/ixy-930/927b17783b8b8272.webp', E'assets/gallery/ixy-930/927b17783b8b8272-thumb.webp', E'ภาพจากกล้อง Canon IXY 930 IS ภาพที่ 61', E'ภาพที่ 61', E'', 60),
(E'ixy-910-samples-26', E'ixy-910', E'samples', E'assets/gallery/ixy-910/b259d0c3f5a5882d.webp', E'assets/gallery/ixy-910/b259d0c3f5a5882d-thumb.webp', E'ภาพจากกล้อง Canon IXY 910 IS ภาพที่ 26', E'ภาพที่ 26', E'', 25),
(E'ixy-910-samples-27', E'ixy-910', E'samples', E'assets/gallery/ixy-910/7a892eb29ca16ac5.webp', E'assets/gallery/ixy-910/7a892eb29ca16ac5-thumb.webp', E'ภาพจากกล้อง Canon IXY 910 IS ภาพที่ 27', E'ภาพที่ 27', E'', 26),
(E'ixy-910-samples-28', E'ixy-910', E'samples', E'assets/gallery/ixy-910/aaaaa8bba9fd4fe3.webp', E'assets/gallery/ixy-910/aaaaa8bba9fd4fe3-thumb.webp', E'ภาพจากกล้อง Canon IXY 910 IS ภาพที่ 28', E'ภาพที่ 28', E'', 27),
(E'ixy-900-samples-22', E'ixy-900', E'samples', E'assets/gallery/ixy-900/6cf770f362cf0112.webp', E'assets/gallery/ixy-900/6cf770f362cf0112-thumb.webp', E'ภาพจากกล้อง Canon IXY 900 IS ภาพที่ 22', E'ภาพที่ 22', E'', 21),
(E'ixy-900-samples-23', E'ixy-900', E'samples', E'assets/gallery/ixy-900/fc83d83fe3ee56fd.webp', E'assets/gallery/ixy-900/fc83d83fe3ee56fd-thumb.webp', E'ภาพจากกล้อง Canon IXY 900 IS ภาพที่ 23', E'ภาพที่ 23', E'', 22),
(E'ixy-900-samples-24', E'ixy-900', E'samples', E'assets/gallery/ixy-900/49103f667ddf268d.webp', E'assets/gallery/ixy-900/49103f667ddf268d-thumb.webp', E'ภาพจากกล้อง Canon IXY 900 IS ภาพที่ 24', E'ภาพที่ 24', E'', 23),
(E'ixy-900-samples-25', E'ixy-900', E'samples', E'assets/gallery/ixy-900/676779a3a0d33743.webp', E'assets/gallery/ixy-900/676779a3a0d33743-thumb.webp', E'ภาพจากกล้อง Canon IXY 900 IS ภาพที่ 25', E'ภาพที่ 25', E'', 24),
(E'ixy-900-samples-26', E'ixy-900', E'samples', E'assets/gallery/ixy-900/0a0e06d9718b8b20.webp', E'assets/gallery/ixy-900/0a0e06d9718b8b20-thumb.webp', E'ภาพจากกล้อง Canon IXY 900 IS ภาพที่ 26', E'ภาพที่ 26', E'', 25),
(E'ixy-900-samples-27', E'ixy-900', E'samples', E'assets/gallery/ixy-900/59aafbfe161a937e.webp', E'assets/gallery/ixy-900/59aafbfe161a937e-thumb.webp', E'ภาพจากกล้อง Canon IXY 900 IS ภาพที่ 27', E'ภาพที่ 27', E'', 26),
(E'ixus-80-samples-1', E'ixus-80', E'samples', E'assets/gallery/ixus-80/332a80348260c6ee.webp', E'assets/gallery/ixus-80/332a80348260c6ee-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 1', E'ภาพที่ 1', E'', 0),
(E'ixus-80-samples-2', E'ixus-80', E'samples', E'assets/gallery/ixus-80/c1b84969d31aa0d5.webp', E'assets/gallery/ixus-80/c1b84969d31aa0d5-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 2', E'ภาพที่ 2', E'', 1),
(E'ixus-80-samples-3', E'ixus-80', E'samples', E'assets/gallery/ixus-80/a5a4e75c2407fc40.webp', E'assets/gallery/ixus-80/a5a4e75c2407fc40-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 3', E'ภาพที่ 3', E'', 2),
(E'ixus-80-samples-4', E'ixus-80', E'samples', E'assets/gallery/ixus-80/01bc814ddf5ce1e5.webp', E'assets/gallery/ixus-80/01bc814ddf5ce1e5-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 4', E'ภาพที่ 4', E'', 3),
(E'ixus-80-samples-5', E'ixus-80', E'samples', E'assets/gallery/ixus-80/02024fb06048f380.webp', E'assets/gallery/ixus-80/02024fb06048f380-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 5', E'ภาพที่ 5', E'', 4),
(E'ixus-80-samples-6', E'ixus-80', E'samples', E'assets/gallery/ixus-80/72426afc824fd974.webp', E'assets/gallery/ixus-80/72426afc824fd974-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 6', E'ภาพที่ 6', E'', 5),
(E'ixus-80-samples-7', E'ixus-80', E'samples', E'assets/gallery/ixus-80/b92302164b989c37.webp', E'assets/gallery/ixus-80/b92302164b989c37-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 7', E'ภาพที่ 7', E'', 6),
(E'ixus-80-samples-8', E'ixus-80', E'samples', E'assets/gallery/ixus-80/11e261f46654bc22.webp', E'assets/gallery/ixus-80/11e261f46654bc22-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 8', E'ภาพที่ 8', E'', 7),
(E'ixus-80-samples-9', E'ixus-80', E'samples', E'assets/gallery/ixus-80/b7a72996ebacc505.webp', E'assets/gallery/ixus-80/b7a72996ebacc505-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 9', E'ภาพที่ 9', E'', 8),
(E'ixus-80-samples-10', E'ixus-80', E'samples', E'assets/gallery/ixus-80/73a1f36b55501553.webp', E'assets/gallery/ixus-80/73a1f36b55501553-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 10', E'ภาพที่ 10', E'', 9),
(E'ixus-80-samples-11', E'ixus-80', E'samples', E'assets/gallery/ixus-80/6700468db1a1c931.webp', E'assets/gallery/ixus-80/6700468db1a1c931-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 11', E'ภาพที่ 11', E'', 10),
(E'ixus-80-samples-12', E'ixus-80', E'samples', E'assets/gallery/ixus-80/6ecfa904f1ff259c.webp', E'assets/gallery/ixus-80/6ecfa904f1ff259c-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 12', E'ภาพที่ 12', E'', 11),
(E'ixus-80-samples-13', E'ixus-80', E'samples', E'assets/gallery/ixus-80/c7582036903b11a5.webp', E'assets/gallery/ixus-80/c7582036903b11a5-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 13', E'ภาพที่ 13', E'', 12),
(E'ixus-80-samples-14', E'ixus-80', E'samples', E'assets/gallery/ixus-80/5533e232a206c1d4.webp', E'assets/gallery/ixus-80/5533e232a206c1d4-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 14', E'ภาพที่ 14', E'', 13),
(E'ixus-80-samples-15', E'ixus-80', E'samples', E'assets/gallery/ixus-80/c7966d400aab3eb0.webp', E'assets/gallery/ixus-80/c7966d400aab3eb0-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 15', E'ภาพที่ 15', E'', 14),
(E'ixus-80-samples-16', E'ixus-80', E'samples', E'assets/gallery/ixus-80/dc2988c6802eca73.webp', E'assets/gallery/ixus-80/dc2988c6802eca73-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 16', E'ภาพที่ 16', E'', 15),
(E'ixus-80-samples-17', E'ixus-80', E'samples', E'assets/gallery/ixus-80/c88b13210d9f8539.webp', E'assets/gallery/ixus-80/c88b13210d9f8539-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 17', E'ภาพที่ 17', E'', 16),
(E'ixus-80-samples-18', E'ixus-80', E'samples', E'assets/gallery/ixus-80/8290652a191f3830.webp', E'assets/gallery/ixus-80/8290652a191f3830-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 18', E'ภาพที่ 18', E'', 17),
(E'ixus-80-samples-19', E'ixus-80', E'samples', E'assets/gallery/ixus-80/b4f8f3bdeb72c6b4.webp', E'assets/gallery/ixus-80/b4f8f3bdeb72c6b4-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 19', E'ภาพที่ 19', E'', 18),
(E'ixus-80-samples-20', E'ixus-80', E'samples', E'assets/gallery/ixus-80/2882b0a9d9c56b9d.webp', E'assets/gallery/ixus-80/2882b0a9d9c56b9d-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 20', E'ภาพที่ 20', E'', 19),
(E'ixus-80-samples-21', E'ixus-80', E'samples', E'assets/gallery/ixus-80/f4759e14bf2d6ece.webp', E'assets/gallery/ixus-80/f4759e14bf2d6ece-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 21', E'ภาพที่ 21', E'', 20),
(E'ixus-80-samples-22', E'ixus-80', E'samples', E'assets/gallery/ixus-80/3a2b0b95e6681a0e.webp', E'assets/gallery/ixus-80/3a2b0b95e6681a0e-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 22', E'ภาพที่ 22', E'', 21),
(E'ixus-80-samples-23', E'ixus-80', E'samples', E'assets/gallery/ixus-80/43a3fb2cf9618eb2.webp', E'assets/gallery/ixus-80/43a3fb2cf9618eb2-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 23', E'ภาพที่ 23', E'', 22),
(E'ixus-80-samples-24', E'ixus-80', E'samples', E'assets/gallery/ixus-80/8d798533cb5d2fa8.webp', E'assets/gallery/ixus-80/8d798533cb5d2fa8-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 24', E'ภาพที่ 24', E'', 23),
(E'ixus-80-samples-25', E'ixus-80', E'samples', E'assets/gallery/ixus-80/d155d1bb70f71a1a.webp', E'assets/gallery/ixus-80/d155d1bb70f71a1a-thumb.webp', E'ภาพจากกล้อง Canon IXUS 80 IS ภาพที่ 25', E'ภาพที่ 25', E'', 24),
(E'ixus-95-samples-34', E'ixus-95', E'samples', E'assets/gallery/ixus-95/78a16f8c73c78802.webp', E'assets/gallery/ixus-95/78a16f8c73c78802-thumb.webp', E'ภาพจากกล้อง Canon IXUS 95 IS ภาพที่ 34', E'ภาพที่ 34', E'', 33),
(E'ixus-95-samples-35', E'ixus-95', E'samples', E'assets/gallery/ixus-95/e846f5375c525671.webp', E'assets/gallery/ixus-95/e846f5375c525671-thumb.webp', E'ภาพจากกล้อง Canon IXUS 95 IS ภาพที่ 35', E'ภาพที่ 35', E'', 34),
(E'ixus-95-samples-36', E'ixus-95', E'samples', E'assets/gallery/ixus-95/84f9698f3f3bb35a.webp', E'assets/gallery/ixus-95/84f9698f3f3bb35a-thumb.webp', E'ภาพจากกล้อง Canon IXUS 95 IS ภาพที่ 36', E'ภาพที่ 36', E'', 35),
(E'ixus-95-samples-37', E'ixus-95', E'samples', E'assets/gallery/ixus-95/6a32330fa44b0060.webp', E'assets/gallery/ixus-95/6a32330fa44b0060-thumb.webp', E'ภาพจากกล้อง Canon IXUS 95 IS ภาพที่ 37', E'ภาพที่ 37', E'', 36),
(E'ixus-95-samples-38', E'ixus-95', E'samples', E'assets/gallery/ixus-95/d3857fdb340d112b.webp', E'assets/gallery/ixus-95/d3857fdb340d112b-thumb.webp', E'ภาพจากกล้อง Canon IXUS 95 IS ภาพที่ 38', E'ภาพที่ 38', E'', 37),
(E'ixus-105-samples-37', E'ixus-105', E'samples', E'assets/gallery/ixus-105/11eb5f927c0bc08a.webp', E'assets/gallery/ixus-105/11eb5f927c0bc08a-thumb.webp', E'ภาพจากกล้อง Canon IXUS 105 ภาพที่ 37', E'ภาพที่ 37', E'', 36),
(E'ixus-105-samples-38', E'ixus-105', E'samples', E'assets/gallery/ixus-105/57a02a2142d30fc6.webp', E'assets/gallery/ixus-105/57a02a2142d30fc6-thumb.webp', E'ภาพจากกล้อง Canon IXUS 105 ภาพที่ 38', E'ภาพที่ 38', E'', 37),
(E'ixus-105-samples-39', E'ixus-105', E'samples', E'assets/gallery/ixus-105/a6d35ac344931086.webp', E'assets/gallery/ixus-105/a6d35ac344931086-thumb.webp', E'ภาพจากกล้อง Canon IXUS 105 ภาพที่ 39', E'ภาพที่ 39', E'', 38),
(E'ixus-105-samples-40', E'ixus-105', E'samples', E'assets/gallery/ixus-105/f1608e98017e4248.webp', E'assets/gallery/ixus-105/f1608e98017e4248-thumb.webp', E'ภาพจากกล้อง Canon IXUS 105 ภาพที่ 40', E'ภาพที่ 40', E'', 39)
) as additions (id, camera_id, kind, src, thumbnail, alt, caption, credit, sort_order)
where exists (select 1 from public.morii_cameras where id = additions.camera_id)
on conflict (id) do nothing;

commit;
