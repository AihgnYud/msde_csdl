-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'dm')
BEGIN
    EXEC('CREATE SCHEMA dm');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dm].[quan_he]') AND type in (N'U'))
BEGIN
    CREATE TABLE dm.quan_he (
        -- Khóa chính Tự tăng (BigInt)
        id tinyint IDENTITY(1,1) PRIMARY KEY,
        ma char(2),
        ten nvarchar(20),
        [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
        -- Quản lý dữ liệu hệ thống (Audit Fields)
        [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
        [created_by]                int NULL,                              -- ID người tạo
        [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
        [updated_by]                int NULL,                              -- ID người sửa
        [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
        [deleted_by]                int NULL,                              -- ID người xóa mềm
        [is_deleted]                BIT NOT NULL DEFAULT 0                   -- 0: Dùng, 1: Xóa mềm                
    );
END
GO
SET IDENTITY_INSERT dm.quan_he ON;
INSERT INTO dm.quan_he (id,ma, ten,trang_thai) VALUES (1, N'00', N'Không',0);
INSERT INTO dm.quan_he (id,ma, ten) VALUES (2, N'11', N'Cha đẻ');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (3, N'12', N'Cha chồng');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (4, N'13', N'Cha vợ');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (5, N'21', N'Mẹ đẻ');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (6, N'22', N'Mẹ chồng');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (7, N'23', N'Mẹ vợ');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (8, N'40', N'Con');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (9, N'50', N'Vợ');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (10, N'60', N'Chồng');
INSERT INTO dm.quan_he (id,ma, ten) VALUES (11, N'70', N'Khác');
SET IDENTITY_INSERT dm.quan_he OFF;
