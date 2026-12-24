create table follows(
    follower_id bigint not null references users (id),
    followee_id bigint not null references users (id),
    created_at timestamptz not null default now(),
    primary key (followee_id, follower_id),
    constraint no_self_follow_check check (followee_id <> follower_id)
);

create index follows_follower_id_followee_id_idx on follows(follower_id, followee_id);