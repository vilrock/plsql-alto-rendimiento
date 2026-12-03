SELECT ROUND(s.VALUE / 1024 / 1024, 1) AS pga_maxima_mb
FROM V$MYSTAT s
JOIN V$STATNAME n ON n.STATISTIC# = s.STATISTIC#
WHERE n.NAME = 'session pga memory max';
