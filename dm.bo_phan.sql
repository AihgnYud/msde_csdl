-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'dm')
BEGIN
    EXEC('CREATE SCHEMA dm');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dm].[bo_phan]') AND type in (N'U'))
BEGIN
   CREATE TABLE dm.bo_phan (
            [id]                    TINYINT IDENTITY(1,1) PRIMARY KEY,
            [ma]         VARCHAR(30) NOT NULL,     
            [ten]        NVARCHAR(150) NOT NULL,   
            [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
            -- Quản lý dữ liệu hệ thống (Audit Fields)
            [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
            [created_by]                int NULL,                              -- ID người tạo
            [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
            [updated_by]                int NULL,                              -- ID người sửa
            [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
            [deleted_by]                int NULL,                              -- ID người xóa mềm
            [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm 
            CONSTRAINT [UQ_dm_bo_phan_ma] UNIQUE ([ma])
        );
END
GO
--SET IDENTITY_INSERT dm.bo_phan ON;

--SET IDENTITY_INSERT dm.bo_phan OFF;
GO
