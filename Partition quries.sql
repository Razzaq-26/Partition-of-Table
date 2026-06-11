

--Step 1: Create Filegroups


       ALTER DATABASE StackOverflow ADD FILEGROUP FG_P1;
       ALTER DATABASE StackOverflow ADD FILEGROUP FG_P2;
       ALTER DATABASE StackOverflow ADD FILEGROUP FG_P3;
       ALTER DATABASE StackOverflow ADD FILEGROUP FG_P4;

       --verified
       SELECT
       data_space_id,
       name,
       type_desc,
       is_default
       FROM sys.filegroups;

--Step 2: Add Files to Filegroups

       ALTER DATABASE StackOverflow
       ADD FILE
       (
       NAME = Votes_P1,
       FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL15.MSSQLSERVER\MSSQL\DATA\Votes_P1.ndf',
       SIZE = 200MB,
       FILEGROWTH = 200MB
       ) TO FILEGROUP FG_P1;

       ALTER DATABASE StackOverflow
       ADD FILE
       (
       NAME = Votes_P2,
       FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL15.MSSQLSERVER\MSSQL\DATA\Votes_P2.ndf',
       SIZE = 200MB,
       FILEGROWTH = 200MB
       ) TO FILEGROUP FG_P2;

       ALTER DATABASE StackOverflow
       ADD FILE
       (
       NAME = Votes_P3,
       FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL15.MSSQLSERVER\MSSQL\DATA\Votes_P3.ndf',
       SIZE = 200MB,
       FILEGROWTH = 200MB
       ) TO FILEGROUP FG_P3;

       ALTER DATABASE StackOverflow
       ADD FILE
       (
       NAME = Votes_P4,
       FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL15.MSSQLSERVER\MSSQL\DATA\Votes_P4.ndf',
       SIZE = 100MB,
       FILEGROWTH = 100MB
       ) TO FILEGROUP FG_P4;
       GO
       -- verified

       SELECT
       df.name AS LogicalName,
       df.physical_name,
       fg.name AS FileGroupName,
       df.size / 128.0 AS SizeMB
       FROM sys.database_files df
       LEFT JOIN sys.filegroups fg
       ON df.data_space_id = fg.data_space_id
       ORDER BY fg.name, df.name;


--Step 3: Create Partition Function
--Based on your max Id ≈ 33,551,687

       CREATE PARTITION FUNCTION PF_Votes (INT)
       AS RANGE LEFT FOR VALUES
       (
       11183895,
       22367791,
       33551687
       );
       GO
       --verified 
       
        SELECT *
        FROM sys.partition_functions;

--Step 4: Create Partition Scheme

      CREATE PARTITION SCHEME PS_Votes
      AS PARTITION PF_Votes
      TO
      (
            FG_P1,
            FG_P2,
            FG_P3,
            FG_P4
       );
       GO
       -- verified  
       
        SELECT name
        FROM sys.partition_schemes;

--5 create the primary key, unique key or alter the exiting based on the requirment  
    
    ALTER TABLE dbo.Votes
    ADD CONSTRAINT PK_Votes_Id
    PRIMARY KEY CLUSTERED (Id)
    ON PS_Votes(Id); 

    CREATE UNIQUE CLUSTERED INDEX CX_Votes_Id
    ON dbo.Votes(Id)
    WITH (DROP_EXISTING = ON)
    ON PS_Votes(Id);

    ALTER TABLE dbo.Votes
    ADD CONSTRAINT PK_Votes_Id
    PRIMARY KEY CLUSTERED (Id)
    ON PS_Votes(Id);

    --verified

        exec sp_helpindex 'TableName';

        SELECT
        name,
        type_desc,
        is_unique,
        is_primary_key
        FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.Votes');

 -- how data is stored in partiton   

        SELECT
        p.partition_number,
        p.rows
        FROM sys.partitions p
        WHERE p.object_id = OBJECT_ID('dbo.Votes')
        AND p.index_id = 1
        ORDER BY p.partition_number;

        -- out put

          partition_number	  rows
              1	             9690080
              2	              453061
              3	               223
              4	                1 

    
    
           -- insert the data
            SET IDENTITY_INSERT dbo.Votes ON;

            INSERT INTO dbo.Votes
            (
            Id,
            PostId,
            UserId,
            BountyAmount,
           VoteTypeId,
           CreationDate
             )
           VALUES
          (
           33551688,
           437,
           NULL,
           NULL,
           3,
          '2026-06-12T00:00:00'
           );

           SET IDENTITY_INSERT dbo.Votes OFF;

     

            SELECT *
            FROM sys.key_constraints
            WHERE parent_object_id = OBJECT_ID('dbo.Votes');

 
 -- set the column to no update by creating triggers or permission

           CREATE TRIGGER TR_Votes_PreventIdUpdate
           ON dbo.Votes
           AFTER UPDATE
           AS
            BEGIN
           IF UPDATE(Id)
            AND SUSER_SNAME() <> 'sa'
           BEGIN
            THROW 50001, 'Id column cannot be updated.', 1;
            END
            END;
 


 
  


       
 