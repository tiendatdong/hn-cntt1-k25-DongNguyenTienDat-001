create database db_dgnl;
use db_dgnl;

-- 1. Tạo bảng
create table Games(
	game_id varchar(5) primary key not null,
    game_name varchar(100) not null,
    genre varchar(50) not null,
    developer varchar(100) not null
);

create table Matches(
	match_id varchar(5) primary key not null,
    game_id varchar(5),
    foreign key(game_id) references Games(game_id),
    arena_name VARCHAR(50) not null,
    start_time datetime not null,
    entry_fee decimal(10,2)
);

create table Players(
	player_id varchar(5) primary key not null,
    nickname varchar(100) not null,
    email varchar(100) not null,
    rank_level varchar(50) not null
);

create table Registrations(
	reg_id int primary key auto_increment not null,
    match_id varchar(5),
    foreign key(match_id) references Matches(match_id),
    player_id varchar(5),
    foreign key(player_id) references Players(player_id),
    game_id varchar(5),
    foreign key(game_id) references Games(game_id),
    team_name varchar(50) not null,
    status varchar(20) not null   -- 'Confirmed', 'Pending', 'Canceled'
);

-- 2.Chèn dữ liệu 
insert into Games(game_id,game_name,genre,developer)
values
	('G01','League of Legends','MOBA','Riot'),
	('G02','Valorant','FPS','Riot'),
	('G03','DOTA 2','MOBA','Valve'),
	('G04','CS2','FPS','Valve');
    
insert into Matches(match_id,game_id,arena_name,start_time,entry_fee)
values
	('S01','G01','Stadium A','2025-11-10 18:00:00','500000.00'),
    ('S02','G02','Studio B','2025-11-10 20:00:00','300000.00'),
    ('S03','G01','Stadium A','2025-11-11 09:00:00','200000.00'),
    ('S04','G04','Online Server','2025-11-12 14:00:00','150000.00');
    
insert into Players(player_id,nickname,email,rank_level)
values
	('P01','Faker','faker@t1.com','Challenger'),
    ('P02','TenZ','tenz@sentinels.com','Radiant'),
    ('P03','S1mple','simple@navi.com','Global Elite');

insert into Registrations(reg_id,match_id,player_id,team_name,status)
values
	(1,'S01','P01','T1','Confirmed'),
    (2,'S02','P02','Sentinels','Confirmed'),
    (3,'S01','P03','NAVI','Canceled'),
    (4,'S04','P01','T1','Confirmed'),
    (5,'S03','P02','MixTeam','Pending');


-- 3. Trận đấu 'S01' có quy mô lớn, tăng lệ phí (entry_fee) thêm 15%.
update Matches
set entry_fee = entry_fee + (entry_fee * 0.15)
where match_id = 'S01';

-- 4. Cập nhật rank_level của người chơi 'Faker' thành 'Legendary'.
update Players 
set rank_level = 'Legendary'
where nickname = 'Faker';

-- 5. Xóa tất cả các đơn đăng ký có trạng thái là 'Canceled'.
delete from Registrations
where status = 'Canceled';

-- 6. Thêm ràng buộc cho cột entry_fee trong bảng Matches,
-- đảm bảo lệ phí thi đấu phải lớn hơn hoặc bằng 0

alter table Matches
modify entry_fee decimal(10,2) check(entry_fee >= 0);

-- 7. Thiết lập giá trị mặc định cho cột status trong bảng Registrations là 'Pending'
-- nếu người dùng không nhập trạng thái.
alter table Registrations
modify status varchar(20) not null default('Pending');

-- 8. Thêm cột nationality (Quốc tịch) vào bảng Players với kiểu dữ liệu VARCHAR(50) sau khi đã tạo bảng.
alter table Players
add column nationnality varchar(50) not null
after rank_level;

-- 9. Liệt kê các trò chơi thuộc thể loại 'MOBA'
select * from Games
where genre = 'MOBA'; 

-- 10. Lấy thông tin nickname, email của những người chơi có tên chứa ký tự 'e'.
select nickname, email from Players
where nickname like '%e%';

-- 11. Hiển thị danh sách các trận đấu gồm match_id, arena_name, start_time,
-- sắp xếp theo start_time giảm dần.
select match_id, arena_name, start_time from Matches
order by start_time desc;

-- 12. Lấy ra 3 trận đấu có lệ phí (entry_fee) thấp nhất.
select match_id,game_id,arena_name, entry_fee from Matches
order by entry_fee asc limit 3;

-- 13. Hiển thị game_name, genre từ bảng Games, bỏ qua game đầu tiên và lấy 2 game tiếp theo.
select  game_name, genre from Games
limit 2 offset 1;

-- 14. Giảm 20% lệ phí (entry_fee) cho tất cả các trận đấu diễn ra tại 'Online Server'.
update Matches
set entry_fee = entry_fee * 0.8
where arena_name = 'Online Server';

-- 15. Chuyển đổi toàn bộ nickname của người chơi trong bảng Players thành chữ in hoa .
update Players
set nickname = upper(nickname);

-- 16. Xóa tất cả các trận đấu (Matches) có lệ phí (entry_fee) bằng 0 (nếu có)
-- và đảm bảo các bản ghi liên quan trong bảng Registrations cũng được xử lý
-- (lưu ý về ràng buộc khóa ngoại).
delete from Matches
where entry_fee = 0;

-- 17. Hiển thị danh sách: reg_id, game_name và team_name của các đơn đăng ký có trạng thái 'Confirmed'.
select r.reg_id, g.game_name, r.team_name from Matches as m
inner join Games as g
on m.game_id = g.game_id
inner join Registrations as r
on m.match_id = r.match_id
where r.status = 'Confirmed';

-- 18. Liệt kê tất cả trò chơi (Games) và thời gian thi đấu (start_time) tương ứng. 
-- Hiển thị cả những game chưa có trận đấu nào được xếp lịch.
select g.game_name, m.start_time from Matches as m
inner join Games as g
on m.game_id = g.game_id;

-- 19. Tính tổng số đơn đăng ký theo từng trạng thái (status).
select sum(reg_id) as tong_don_dang_ky, status from Registrations
group by reg_id;

-- 20. Thống kê số lượng trận đấu mà mỗi người chơi đã đăng ký. Chỉ hiện những người đăng ký từ 2 trận trở lên.

-- 21. Lấy thông tin các trận đấu có lệ phí thấp hơn lệ phí trung bình của tất cả các trận.
select game_id,arena_name from Matches
where entry_fee < (select avg(entry_fee) from Matches);

-- 22. Hiển thị nickname và rank_level của những người chơi đã đăng ký tham gia game 'League of Legends'.
select p.nickname, p.rank_level from Registrations as r
inner join Players as p
on r.player_id = p.player_id
inner join Games as g
on r.game_id = g.game_id
where g.genre = 'League of Legends';

-- 23. Liệt kê danh sách các trận đấu diễn ra trong tháng 11 năm 2025.
select match_id,game_id,arena_name,start_time from Matches
where start_time between '2025-11-01' and '2025-11-31';

select * from Games;
select * from Matches;
select * from Players;
select * from Registrations;


