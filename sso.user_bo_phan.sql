-- Tạo Schema 'sso' nếu chưa tồn tại trong SQL Server
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'sso')
BEGIN
    EXEC('CREATE SCHEMA sso');
END
GO

-- 2. Tạo Bảng sso.user_bo_phan
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[sso].[user_bo_phan]') AND type in (N'U'))
BEGIN
    CREATE TABLE sso.user_bo_phan (
        [id]            INT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_sso_user_bo_phan] PRIMARY KEY,
        [user_id]       INT NOT NULL,
        [bo_phan_id]    INT NOT NULL,
        [is_chinh]      BIT NOT NULL CONSTRAINT [DF_sso_user_bp_chinh] DEFAULT (1), -- 1: Bộ phận chính, 0: Kiêm nhiệm
        [trang_thai]    TINYINT NOT NULL CONSTRAINT [DF_sso_user_bp_tt] DEFAULT (1),    -- 1: Hoạt động, 0: Khóa        
        -- Quản lý vòng đời dữ liệu (Audit Fields)
        created_at DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
        created_by int NULL,
        updated_at DATETIMEOFFSET NULL,
        updated_by int NULL,
        deleted_at DATETIMEOFFSET NULL,         -- Thời điểm xóa mềm
        deleted_by INT NULL,                    -- Người thực hiện xóa mềm
        is_deleted BIT NOT NULL DEFAULT 0,          -- Soft Delete (1: Đã xóa, 0: Đang hoạt động)
         CONSTRAINT [FK_sso_user_bo_phan_user]
            FOREIGN KEY ([user_id]) REFERENCES [sso].[users] ([id]),
        CONSTRAINT [FK_sso_user_bo_phan_bo_phan]
            FOREIGN KEY ([bo_phan_id]) REFERENCES [dm].[bo_phan] ([id])
    );
END
GO
