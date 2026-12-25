-- 台中吃什麼 資料庫完整建置與 24 家示範資料
-- 匯入方式：打開 MySQL Workbench -> File -> Open SQL Script -> 全選執行 (閃電圖示)

CREATE DATABASE IF NOT EXISTS taichung_food CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE taichung_food;

DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS user_favorites;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS restaurant_attributes;
DROP TABLE IF EXISTS restaurant_types;
DROP TABLE IF EXISTS restaurants;

CREATE TABLE restaurants (
  id VARCHAR(16) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  area VARCHAR(30) NOT NULL,
  lat DECIMAL(9,6) NOT NULL,
  lng DECIMAL(9,6) NOT NULL,
  price_avg INT NOT NULL,
  rating DECIMAL(2,1) NOT NULL,
  review_count INT NOT NULL DEFAULT 0,
  open_time CHAR(5) NOT NULL,
  close_time CHAR(5) NOT NULL,
  off_day TINYINT NOT NULL DEFAULT -1,
  description TEXT,
  image_key VARCHAR(32) DEFAULT '',
  phone VARCHAR(30) DEFAULT '',
  context_tags VARCHAR(32) DEFAULT '',
  is_active TINYINT(1) NOT NULL DEFAULT 1
);

CREATE TABLE restaurant_types (
  restaurant_id VARCHAR(16) NOT NULL,
  type_name VARCHAR(20) NOT NULL,
  PRIMARY KEY (restaurant_id, type_name),
  CONSTRAINT fk_rt_r FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE
);

CREATE TABLE restaurant_attributes (
  restaurant_id VARCHAR(16) PRIMARY KEY,
  ambience TINYINT NOT NULL,
  privacy TINYINT NOT NULL,
  portion TINYINT NOT NULL,
  deal VARCHAR(100) DEFAULT '',
  serve_mins INT NOT NULL,
  wait_mins INT NOT NULL,
  seats INT NOT NULL,
  transit TINYINT NOT NULL,
  indoor TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_ra_r FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE
);

CREATE TABLE menu_items (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  restaurant_id VARCHAR(16) NOT NULL,
  name VARCHAR(100) NOT NULL,
  price INT NOT NULL,
  flags VARCHAR(10) NOT NULL DEFAULT '',
  CONSTRAINT fk_mi_r FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE
);

CREATE TABLE user_favorites (
  user_key VARCHAR(120) NOT NULL,
  restaurant_id VARCHAR(16) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_key, restaurant_id),
  CONSTRAINT fk_uf_r FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE
);

CREATE TABLE reservations (
  code VARCHAR(16) PRIMARY KEY,
  user_key VARCHAR(120) NOT NULL,
  restaurant_id VARCHAR(16) NOT NULL,
  book_date DATE NOT NULL,
  book_time CHAR(5) NOT NULL,
  party_size INT NOT NULL,
  contact_name VARCHAR(50) NOT NULL,
  contact_phone VARCHAR(20) NOT NULL,
  note VARCHAR(255) DEFAULT '',
  is_cancelled TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_rv_r FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE
);

-- 匯入 24 家餐廳主資料
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r1','綠川老麵舖','中區',24.1405,120.6835,110,4.5,892,'10:30','20:00',1,'綠川旁三十年老麵攤，乾麵醬汁是招牌。','ramen','04-555-0101','SWHF');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r2','柳川鍋物所','西區',24.1418,120.672,380,4.4,1204,'11:30','23:00',-1,'個人小火鍋，湯頭可選不辣與蔬食。','','04-555-0102','SDWH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r3','一中巷口小吃','北區',24.149,120.6858,80,4.3,2310,'15:00','24:00',-1,'一中商圈學生愛店，一次吃到好幾樣台中小吃。','tw','04-555-0103','SGNH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r4','逢甲炭烤巷','西屯',24.1795,120.6455,220,4.2,1876,'17:00','01:00',-1,'逢甲夜市旁的炭烤串燒，宵夜時段人最多。','steak','04-555-0104','GNH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r5','審計晨光早午餐','西區',24.1452,120.6628,260,4.6,958,'08:00','16:00',2,'審計新村老宿舍改建，窗邊座位很搶手。','','04-555-0105','DFLM');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r6','勤美職人拉麵','西區',24.1515,120.664,290,4.5,1532,'11:30','21:30',-1,'濃厚豚骨湯熬十二小時，另有蔬菜拉麵。','ramen','04-555-0106','SDWH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r7','七期海港丼','西屯',24.1665,120.642,420,4.4,744,'11:00','21:00',1,'每日漁港直送生魚，丼飯份量大。','sushi','04-555-0107','DSLC');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r8','南屯老街飯湯','南屯',24.138,120.643,100,4.3,612,'06:30','14:00',3,'南屯老街早午市，爌肉飯配魚肚湯。','lurou','04-555-0108','SFWM');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r9','大坑山腳素食麵','北屯',24.1755,120.73,120,4.4,418,'11:00','20:00',-1,'全素麵館，爬完大坑步道的人常來。','ramen','04-555-0109','SFLW');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r10','東海藝術街咖哩','龍井',24.1825,120.599,200,4.3,690,'11:30','20:30',4,'東海藝術街小巷裡的日式咖哩。','don','04-555-0110','SDHW');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r11','台中站前豆花','中區',24.1388,120.6855,60,4.5,1120,'12:00','22:00',-1,'手工豆花與芋圓，逛完車站商圈的甜點。','','04-555-0111','SDFCL');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r12','公益路燒肉亭','南屯',24.15,120.652,680,4.6,2045,'17:00','23:30',-1,'公益路餐廳一條街上的燒肉店，適合聚餐。','steak','04-555-0112','DGFHN');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r13','精明一街義麵坊','西區',24.1575,120.656,330,4.2,563,'11:30','21:00',-1,'精明一街露天座位，義大利麵與燉飯。','pasta','04-555-0113','DGH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r14','北屯阿嬤米糕','北屯',24.165,120.699,70,4.4,834,'07:00','15:00',0,'在地人吃了三代的米糕和四神湯。','lurou','04-555-0114','SFWM');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r15','高鐵站前牛肉麵','烏日',24.1135,120.617,180,4.1,510,'10:00','21:00',-1,'高鐵站附近，搭車前很方便。','ramen','04-555-0115','SWH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r16','草悟道鬆餅屋','西區',24.153,120.663,220,4.3,921,'10:00','21:00',-1,'草悟道散步途中的鬆餅與冰淇淋。','','04-555-0116','DFC');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r17','文心路麻辣火鍋','南屯',24.153,120.647,520,4.4,1650,'11:30','02:00',-1,'開到凌晨兩點的麻辣鍋，也有不辣菌菇鍋。','','04-555-0117','GFWHN');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r18','東區眷村麵食館','東區',24.1365,120.699,90,4.2,455,'10:30','20:00',1,'手擀麵條與現包餃子，眷村口味。','ramen','04-555-0118','SFWH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r19','忠孝夜市鹹酥雞','南區',24.131,120.69,120,4.0,1380,'17:00','01:00',-1,'忠孝夜市排隊鹹酥雞。','tw','04-555-0119','SGNH');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r20','西屯港式點心樓','西屯',24.164,120.645,350,4.3,780,'11:00','22:00',-1,'港式點心現點現蒸，可訂包廂。','tw','04-555-0120','FGW');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r21','大里溫州大餛飩','大里',24.1,120.68,85,4.2,390,'07:00','19:00',-1,'皮薄餡大的溫州餛飩。','ramen','04-555-0121','SWLM');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r22','中興街手作甜湯','西區',24.1468,120.668,70,4.4,605,'13:00','23:00',-1,'冬天燒仙草、夏天杏仁豆腐。','','04-555-0122','SDWCN');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r23','逢甲越南河粉','西屯',24.178,120.647,140,4.2,970,'11:00','22:00',-1,'清甜牛骨湯頭，也有素食河粉。','ramen','04-555-0123','SLW');
INSERT INTO restaurants (id,name,area,lat,lng,price_avg,rating,review_count,open_time,close_time,off_day,description,image_key,phone,context_tags) VALUES ('r24','三民路韓式拌飯','北區',24.146,120.68,210,4.3,712,'11:00','21:00',-1,'石鍋拌飯與小菜無限續。','bibim','04-555-0124','SDWH');

-- 匯入餐廳料理類型
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r1','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r2','火鍋');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r3','小吃');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r4','燒烤');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r4','小吃');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r5','早午餐');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r6','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r6','日式');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r7','日式');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r7','飯');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r8','飯');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r8','小吃');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r9','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r10','飯');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r11','甜點');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r12','燒烤');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r12','日式');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r13','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r14','飯');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r14','小吃');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r15','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r16','甜點');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r16','早午餐');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r17','火鍋');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r18','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r19','小吃');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r20','飯');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r21','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r21','小吃');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r22','甜點');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r23','麵');
INSERT INTO restaurant_types (restaurant_id,type_name) VALUES ('r24','飯');

-- 匯入餐廳情境屬性
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r1',2,1,4,'',5,10,24,5,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r2',4,3,4,'平日午間套餐 9 折',12,15,50,4,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r3',1,1,3,'學生證送飲料',5,15,20,4,0);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r4',2,1,3,'',15,20,30,3,0);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r5',5,4,3,'',20,30,28,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r6',3,2,4,'',8,25,22,4,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r7',4,3,4,'',12,20,30,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r8',1,1,4,'',3,5,30,2,0);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r9',2,2,4,'',8,5,32,1,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r10',4,4,4,'學生套餐折 20 元',10,10,20,2,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r11',2,1,3,'',3,5,30,5,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r12',5,5,4,'生日當月送和牛一份',20,30,120,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r13',5,4,3,'',15,15,40,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r14',1,1,3,'',3,5,25,2,0);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r15',2,1,4,'',6,5,40,5,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r16',4,3,2,'',15,20,30,4,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r17',3,4,5,'4 人同行 1 人免鍋底',10,25,150,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r18',2,1,4,'麵條免費加大',6,10,30,2,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r19',1,1,4,'',10,15,0,3,0);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r20',3,4,3,'',12,20,160,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r21',1,1,4,'',4,5,20,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r22',3,2,3,'',3,5,24,4,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r23',2,1,4,'午間加 30 元送春捲',7,10,40,3,1);
INSERT INTO restaurant_attributes (restaurant_id,ambience,privacy,portion,deal,serve_mins,wait_mins,seats,transit,indoor) VALUES ('r24',3,2,5,'小菜無限續',8,10,45,4,1);

-- 匯入菜單明細
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r1','招牌乾麵',70,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r1','紅燒牛肉麵',160,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r1','麻辣乾拌麵',90,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r1','鮮肉餛飩湯',60,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r1','燙青菜',40,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r2','昆布雞肉鍋',320,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r2','麻辣鴨血鍋',360,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r2','海鮮豪華鍋',480,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r2','雪花牛鍋',420,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r2','蔬食養生鍋',300,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r3','肉圓',45,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r3','豬血糕',35,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r3','炸花枝丸',60,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r3','麻辣臭豆腐',70,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r3','蔥油餅',40,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r4','鹽烤雞腿',120,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r4','炭烤透抽',180,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r4','麻辣烤玉米',70,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r4','牛五花串',150,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r4','烤香菇',60,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r5','班尼迪克蛋',260,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r5','煙燻鮭魚貝果',240,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r5','蔬菜烘蛋',220,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r5','厚切牛肉堡',290,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r5','鬆餅拼盤',230,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r6','豚骨拉麵',270,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r6','辣味噌拉麵',290,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r6','魚介沾麵',300,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r6','蔬菜拉麵',260,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r7','綜合生魚丼',480,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r7','炙燒鮭魚丼',420,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r7','和牛丼',520,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r7','親子丼',280,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r8','爌肉飯',60,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r8','雞肉飯',50,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r8','虱目魚肚湯',90,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r8','滷白菜',40,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r8','辣味油豆腐',35,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r9','香椿拌麵',80,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r9','麻辣素麵',100,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r9','素什錦湯麵',110,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r9','豆皮飯',90,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r10','雞腿咖哩飯',200,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r10','牛筋咖哩飯',230,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r10','海鮮咖哩飯',250,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r10','野菜咖哩飯',180,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r10','辛口豬肉咖哩',210,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r11','花生豆花',50,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r11','芋圓豆花',60,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r11','粉粿冰',65,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r12','和牛燒肉套餐',880,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r12','豬梅花燒肉套餐',520,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r12','海鮮燒烤盤',650,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r12','蔬菜拼盤',180,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r12','辣味噌烤雞',380,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r13','青醬雞肉麵',320,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r13','辣味茄汁麵',300,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r13','蛤蜊白酒麵',360,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r13','野菇燉飯',310,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r13','牛排義大利麵',420,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r14','米糕',45,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r14','四神湯',50,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r14','肉羹湯',55,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r14','炒米粉',40,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r15','清燉牛肉麵',180,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r15','紅燒牛肉麵',180,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r15','麻辣牛肉麵',200,'sb');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r15','番茄雞湯麵',150,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r15','陽春麵',60,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r16','莓果鬆餅',220,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r16','太妃糖鬆餅',200,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r16','煙燻雞肉鬆餅',260,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r16','抹茶冰淇淋',120,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r17','麻辣鴛鴦鍋',480,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r17','牛肉拼盤',380,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r17','海鮮拼盤',420,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r17','菌菇鍋',380,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r17','豬肉拼盤',320,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r18','炸醬麵',75,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r18','酸辣湯餃',85,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r18','牛肉餡餅',50,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r18','素蒸餃',60,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r18','酸菜白肉麵',90,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r19','鹹酥雞',80,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r19','炸魷魚',100,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r19','甜不辣',40,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r19','炸杏鮑菇',60,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r19','胡椒辣雞翅',90,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r20','鮮蝦餃',140,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r20','蜜汁叉燒包',100,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r20','港式蘿蔔糕',90,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r20','滑蛋牛肉飯',220,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r20','蔬菜腸粉',110,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r21','溫州大餛飩湯',75,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r21','麻醬乾拌麵',45,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r21','紅油抄手',85,'s');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r22','燒仙草',60,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r22','紅豆湯圓',65,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r22','杏仁豆腐',70,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r23','牛肉河粉',150,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r23','雞肉河粉',130,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r23','酸辣海鮮河粉',170,'sf');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r23','素食河粉',120,'v');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r23','越式法國麵包',80,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r24','石鍋拌飯',200,'');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r24','辣炒年糕',150,'sv');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r24','海鮮煎餅',220,'f');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r24','韓式烤牛肉飯',260,'b');
INSERT INTO menu_items (restaurant_id,name,price,flags) VALUES ('r24','嫩豆腐鍋',190,'sf');

-- 驗證匯入筆數
SELECT COUNT(*) AS total_restaurants FROM restaurants;
SELECT COUNT(*) AS total_menu_items FROM menu_items;