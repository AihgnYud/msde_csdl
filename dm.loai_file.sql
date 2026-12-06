-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'dm')
BEGIN
    EXEC('CREATE SCHEMA dm');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dm].[loai_file]') AND type in (N'U'))
BEGIN
   CREATE TABLE dm.loai_file (
            [id]                    smallint IDENTITY(1,1) PRIMARY KEY,
            [ma]         VARCHAR(50) NOT NULL,     -- VD: 'DSXN','CVDN',
            [ten]        NVARCHAR(150) NOT NULL,          -- VD: N'Danh sách xác nhận',            
            [loai_giao_dich_id]          smallint NOT NULL,       -- join với dm.loai_giao_dich để lấy ma là Mã nhóm nghiệp vụ: BHYT_DV, BHYT_C1 , BHYT_CAP (cấp thẻ bhyt), BHYT_GIAHAN, BHXH_DH 
            --là N'File về nghiệp vụ BHYT tại đơn vị', 'File nghiệp vụ BHYT tại BHXH QĐ'                         
            [nhom_file]         VARCHAR(20) NULL,--'DINH_KEM' -- Xác định là loại file dính kèm, hay số hóa, hay lưu trữ
            --Cấu trúc đường dẫn quy ước: 
            --{nhom_file}_{nhom_nv}/{YYYY}/{ma_dv_c2}/dv{madv}_yyyyMMddHHmmss_v1_ma_loai_file_5kytuNgaunhien.pdf
            --+ Với các file có mã loại thuộc nhóm DINH_KEM file đơn vị (đơn vị có mã dv là 0731)
            --ký xác nhận thẻ BHYT thì thuộc nhóm nghiệp vụ BHYT_DV thì đường dẫn như sau:
            -- DINH_KEM_BHYT_DV/2026/07/dv0731_20261130052050_v1_dsxn_8ztkh.pdf
            --Trong đó v1 là số phiên bản ký số (trong danh sách có 3 người ký thì v1 là người 1 đã ký
            --, v0 là file do phần mềm sinh ra ban đầu)
            [bat_buoc]        BIT NOT NULL DEFAULT (0), -- Bắt buộc phải có file đính kèm
            [thu_tu_hien_thi] TINYINT NOT NULL DEFAULT (0),-- Thứ tự hiển thị trên giao diện

            [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
            -- Quản lý dữ liệu hệ thống (Audit Fields)
            [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
            [created_by]                int NULL,                              -- ID người tạo
            [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
            [updated_by]                int NULL,                              -- ID người sửa
            [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
            [deleted_by]                int NULL,                              -- ID người xóa mềm
            [is_deleted]                BIT NOT NULL DEFAULT 0,                   -- 0: Dùng, 1: Xóa mềm 
            CONSTRAINT [UQ_dm_loai_file_ma_idgd] UNIQUE ([ma], [loai_giao_dich_id]),
            CONSTRAINT [UQ_dm_loai_file_id_idgd] UNIQUE ([id], [loai_giao_dich_id]),
            CONSTRAINT [FK_dm_loai_file_loai_gd] FOREIGN KEY ([loai_giao_dich_id]) REFERENCES [dm].[loai_giao_dich] ([id])
        );
END
GO
--SET IDENTITY_INSERT dm.loai_file ON;
INSERT INTO dm.loai_file (
    [ma],
    [ten],   
    [nhom_file],
    [trang_thai]    
)
VALUES (
    'DSXN',
    N'Danh sách xác nhận thẻ BHYT',    
    'DINH_KEM',
    1    
);
--SET IDENTITY_INSERT dm.loai_file OFF;
GO

--05/12/2026 chỉnh sửa bảng dm_file
-- 1. Xóa constraint UNIQUE cũ trên cột [ma] (nếu có)
-- Thêm 2 cột là file bắt buộc hay không, hay là thứ tự hiển thị

ALTER TABLE [dm].[loai_file]
ADD [bat_buoc]        BIT NOT NULL DEFAULT (0),
    [thu_tu_hien_thi] TINYINT NOT NULL DEFAULT (0);


-- Đổi trường [nhom_nv]         VARCHAR(20) NULL,--VD: BHYT_DV, BHYT_C1 , BHYT_CAP (cấp thẻ bhyt), BHYT_GIAHAN, BHXH_DH 
-- Thành trường [loai_giao_dich_id]          smallint NOT NULL,       -- join với dm.loai_giao_dich để lấy ma là Mã nhóm nghiệp vụ: BHYT_DV, BHYT_C1 , BHYT_CAP (cấp thẻ bhyt), BHYT_GIAHAN, BHXH_DH 