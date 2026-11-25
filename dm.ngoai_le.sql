-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'dm')
BEGIN
    EXEC('CREATE SCHEMA dm');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dm].[ngoai_le]') AND type in (N'U'))
BEGIN
    CREATE TABLE dm.ngoai_le (
        -- Khóa chính Tự tăng (BigInt)
        id smallint IDENTITY(1,1) PRIMARY KEY,
        ma varchar(30)   NOT NULL UNIQUE,--'LECH_QD_TNLD_BNN','LECH_CSDLQG_DANCU', 
        ten nvarchar(200) not null,--'Lệch mức hưởng tự tính so với QĐ hưởng TNLĐ_BNN'
        can_cap_tren_duyet bit NOT NULL DEFAULT 0,     -- cần người thứ 2 phê duyệt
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
--SET IDENTITY_INSERT dm.ngoai_le ON;
--SET IDENTITY_INSERT dm.ngoai_le OFF;
