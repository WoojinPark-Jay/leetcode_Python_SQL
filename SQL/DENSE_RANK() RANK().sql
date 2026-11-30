--  DENSE_RANK( ) OVER([ query_partition_clause ] order_by_clause)
-- Write a SQL query to rank scores.
SELECT Score, DENSE_RANK() OVER (ORDER BY Score DESC) Rank
FROM Scores;


SELECT restaurant,
  amount,
  rank() over (order by amount desc ) ,
  dense_rank() over (order by amount desc ) 
from sales ; 



| restaurant | amount | rank | dense_rank |
| ---------- | ------ | ---- | ---------- |
| 맘스터치       | 500    | 1    | 1          |
| 버거킹        | 500    | 1    | 1          |
| 김밥천국       | 300    | 3    | 2          |
| 본죽         | 300    | 3    | 2          |
| 서브웨이       | 200    | 5    | 3          |
| 이삭토스트      | 100    | 6    | 4          |


SELECT region, restaurant, amount,
  ROW_NUMBER() OVER (PARTITION BY region ORDER BY amount DESC) AS rn,
  RANK()       OVER (PARTITION BY region ORDER BY amount DESC) AS rnk,
  DENSE_RANK() OVER (PARTITION BY region ORDER BY amount DESC) AS drnk
FROM sales
ORDER BY region, amount DESC;

| region | restaurant | amount | rn | rnk | drnk |
| ------ | ---------- | ------ | -- | --- | ---- |
| 부산     | 서브웨이       | 400    | 1  | 1   | 1    |
| 부산     | 이삭토스트      | 300    | 2  | 2   | 2    |
| 부산     | 롯데리아       | 300    | 3  | 2   | 2    |
| 서울     | 맘스터치       | 500    | 1  | 1   | 1    |
| 서울     | 버거킹        | 500    | 2  | 1   | 1    |
| 서울     | 김밥천국       | 300    | 3  | 3   | 2    |
| 서울     | 본죽         | 200    | 4  | 4   | 3    |

|        | GROUP BY region | PARTITION BY region  |
| ------ | --------------- | -------------------- |
| 결과 행 수 | 2행 (지역당 1행)     | 7행 (원래 행 그대로)        |
| 용도     | 지역별 합계, 평균      | 각 행에 지역 내 순위나 비율 붙이기 |






