-- im using StockOverFlow database and table is votes

-- we can create the partiton on heap table, cluster index , noncluster index 


       --verified

        exec sp_helpindex 'TableName';

        SELECT
        name,
        type_desc,
        is_unique,
        is_primary_key
        FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.Votes');

-- how many rows in a table

    SELECT
    SCHEMA_NAME(t.schema_id) AS SchemaName,
    t.name AS TableName,
    SUM(p.rows) AS RowCounts
    FROM sys.tables t
    INNER JOIN sys.partitions p
    ON t.object_id = p.object_id
    WHERE p.index_id IN (0,1)  -- Heap or Clustered Index
    GROUP BY t.schema_id, t.name
    ORDER BY RowCounts DESC;

--out put (10143363 rows)

--check which index the table have

     exec sp_helpindex 'votes' 


     select  top(5) * from dbo.votes

Id	PostId	UserId	BountyAmount	VoteTypeId	CreationDate
1	NULL	NULL	2	              2008-07-31 00:00:00.000
3	NULL	NULL	2	              2008-07-31 00:00:00.000
2	NULL	NULL	2	              2008-07-31 00:00:00.000
4	NULL	NULL	2	              2008-07-31 00:00:00.000
6	NULL	NULL	2	              2008-07-31 00:00:00.000

--im going to partion the table through id have primary key as well

-- find the heighst id of the row

    SELECT TOP (1) *
    FROM dbo.Votes
    ORDER BY Id DESC;
    
    --out put
    -- total ids (33551687)

    --total rows are 10143363

   -- there is big difference bwtween rows and IDs


-- check the row through IDs

--1 frist part

    WITH CTE AS
  (
    SELECT
        Id,
        ROW_NUMBER() OVER (ORDER BY Id) AS RN
    FROM dbo.Votes
  )
  SELECT *
  FROM CTE
  WHERE RN BETWEEN 1 AND 3381121;
  --out put 3381121 rows

--- 2 second part

   WITH CTE AS
   (
    SELECT
        Id,
        ROW_NUMBER() OVER (ORDER BY Id) AS RN
    FROM dbo.Votes
   )
   SELECT *
   FROM CTE
   WHERE RN BETWEEN 3381122 AND 6762242;
   --out put 3381121 rows


-- 3 third part

   WITH CTE AS
   (
    SELECT
        Id,
        ROW_NUMBER() OVER (ORDER BY Id) AS RN
    FROM dbo.Votes
    )
    SELECT *
    FROM CTE
    WHERE RN BETWEEN 6762243 AND 10143364;
    --out put 3381121 rows


--4 how to divide the partition file by rows

   --divide the rows through IDs    1      to    3381121 in one partition file

   --divide the rows through IDs  3381122  to    6762242 in one partition file

   --divide the rows through IDs  6762243  to    10143364 in one partition file

   -- >10143365 in fourth file

--5 check the size of data file and log file

       SELECT 
       file_id,
       name AS LogicalName,
       type_desc AS FileType,
       physical_name AS PhysicalFilePath,
       size * 8 / 1024 AS TotalSizeMB,
       (size * 8 / 1024) - (FILEPROPERTY(name, 'SpaceUsed') * 8 / 1024) AS FreeSpaceMB
       FROM sys.database_files;
       GO




      1      to    3381121 in  one    partition file

    3381122  to    6762242 in second  partition file

   6762243  to    10143364 in third   partition file

   10143365 in fourth file
     