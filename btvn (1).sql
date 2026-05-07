CREATE DATABASE SESSION12;
USE SESSION12;

create table users (
    user_id int primary key auto_increment,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int primary key auto_increment,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id) on delete cascade
);

create table comments (
    comment_id int primary key auto_increment,
    post_id int,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references posts(post_id) on delete cascade,
    foreign key (user_id) references users(user_id) on delete cascade
);

create table friends (
    user_id int,
    friend_id int,
    status varchar(20),
    primary key (user_id, friend_id),
    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (friend_id) references users(user_id) on delete cascade,
    check (status in ('pending','accepted')),
    check (user_id <> friend_id)
);

create table likes (
    user_id int,
    post_id int,
    primary key (user_id, post_id),
    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (post_id) references posts(post_id) on delete cascade
);

insert into users(username, password, email) values
('truongdev', '123456', 'truong@gmail.com'),
('minhpham', '123456', 'minh@gmail.com'),
('lananh', '123456', 'lananh@gmail.com'),
('hoangit', '123456', 'hoang@gmail.com'),
('thuytran', '123456', 'thuy@gmail.com');

insert into posts(user_id, content) values
(1, 'Xin chao moi nguoi'),
(2, 'Hom nay troi dep'),
(3, 'Dang hoc mysql'),
(1, 'Toi yeu lap trinh'),
(4, 'Cuoi tuan di cafe khong');

insert into comments(post_id, user_id, content) values
(1, 2, 'Chao ban'),
(1, 3, 'Bai viet hay'),
(2, 1, 'Dung vay'),
(3, 4, 'Mysql rat huu ich'),
(4, 5, 'Lap trinh vui ma');

insert into friends(user_id, friend_id, status) values
(1, 2, 'accepted'),
(1, 3, 'accepted'),
(2, 4, 'pending'),
(3, 5, 'accepted'),
(4, 5, 'accepted');

insert into likes(user_id, post_id) values
(1, 2),
(2, 1),
(3, 1),
(4, 3),
(5, 4);

create index idx_posts_created_at
on posts(created_at);

create view view_user_info as
select
    user_id,
    username,
    email,
    created_at
from users;

create view view_post_statistics as
select
    p.post_id,
    p.content,
    u.username,
    count(distinct l.user_id) as total_likes,
    count(distinct c.comment_id) as total_comments
from posts p
join users u
    on p.user_id = u.user_id
left join likes l
    on p.post_id = l.post_id
left join comments c
    on p.post_id = c.post_id
where p.is_deleted = false
group by p.post_id, p.content, u.username;

delimiter //
create procedure sp_add_user(
    in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin
    if exists (
        select 1
        from users
        where email = p_email
    ) then
        signal sqlstate '45000'
        set message_text = 'Email da duoc su dung';
    else
        insert into users(username, password, email)
        values (p_username, p_password, p_email);
    end if;
end //
delimiter ;

delimiter //
create procedure sp_create_post(
    in p_user_id int,
    in p_content text,
    out p_new_post_id int
)
begin
    insert into posts(user_id, content)
    values (p_user_id, p_content);

    set p_new_post_id = last_insert_id();
end //
delimiter ;

delimiter //
create procedure sp_get_friends(
    in p_user_id int,
    in p_limit int,
    in p_offset int
)
begin
    select
        u.user_id,
        u.username,
        u.email
    from friends f
    join users u
        on (
            u.user_id = f.friend_id
            and f.user_id = p_user_id
        )
        or (
            u.user_id = f.user_id
            and f.friend_id = p_user_id
        )
    where f.status = 'accepted'
    limit p_offset, p_limit;
end //
delimiter ;