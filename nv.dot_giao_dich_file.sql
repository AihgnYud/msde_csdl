-- 1. Tạo Schema nv (Nghiệp vụ) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'nv')
BEGIN
    EXEC('CREATE SCHEMA nv');
END
GO
-- 2. Tạo Bảng nv.dot_giao_dich_file
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[nv].[dot_giao_dich_file]') AND type in (N'U'))
BEGIN
    CREATE TABLE nv.dot_giao_dich_file (
    [id]                  BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_nv_dot_giao_dich_file] PRIMARY KEY,
    [dot_giao_dich_id]    BIGINT NOT NULL,
    [file_id]             BIGINT NOT NULL,              -- Trỏ tới bảng tệp trong schema luutru.Dinh_kem
    [loai_file]           TINYINT NOT NULL,             -- Quy ước: 1=Bản ký số do pm sinh ra, 2=Tệp số hóa đính kèm, 3=Tài liệu đính kèm...
    [loai_file_id] smallint not null, -- Để join sang bảng dm.loai_file để xác định loại file nào.
    [loai_giao_dich_id]          smallint NOT NULL,       -- join với dm.loai_giao_dich để lấy ma là Mã nhóm nghiệp vụ: BHYT_DV, BHYT_C1 , BHYT_CAP (cấp thẻ bhyt), BHYT_GIAHAN, BHXH_DH 
    [phien_ban_ky]        TINYINT NULL,                 --0=v0 1=v1, 2=v2, 3=v3... (nếu là bản ký)
    [la_ban_hien_hanh] BIT NOT NULL CONSTRAINT [DF_nv_dgd_file_hien_hanh] DEFAULT (1),
    [thu_tu_hien_thi]  TINYINT NULL CONSTRAINT [DF_nv_dgd_file_thu_tu] DEFAULT (0),
    [ghi_chu]             NVARCHAR(250) NULL,    
    [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
    --------------------------------------------------------------------------------
    [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
    [created_by]                INT NULL,                              -- ID người tạo
    [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
    [updated_by]                INT NULL,                              -- ID người sửa
    [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
    [deleted_by]                INT NULL,                              -- ID người xóa mềm
    [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm
   CONSTRAINT [FK_nv_dot_giao_dich_file_dot]
            FOREIGN KEY ([dot_giao_dich_id]) REFERENCES [nv].[dot_giao_dich] ([id]),
        CONSTRAINT [FK_nv_dot_giao_dich_file_file]
            FOREIGN KEY ([file_id]) REFERENCES [luutru].[file_dinh_kem] ([id]),
          CONSTRAINT [FK_nv_dot_giao_dich_loai_file_loaigd_id]
        FOREIGN KEY ([loai_file_id], [loai_giao_dich_id]) REFERENCES [dm].[loai_file] ([id], [loai_giao_dich_id])
   );
   CREATE INDEX [IX_nv_dot_giao_dich_file_dot_loai]
        ON [nv].[dot_giao_dich_file] ([dot_giao_dich_id], [loai_file], [la_ban_hien_hanh])
        WHERE [is_deleted] = 0;
End
