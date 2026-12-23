/* 02_Backup_Instructions.sql — sauvegarde obligatoire avant migration.
   Écrit un .bak dans le dossier de sauvegarde par défaut de l'instance, puis le vérifie.
   Le .bak n'est jamais versionné (voir .gitignore). */
USE master;
GO
SET NOCOUNT ON;
DECLARE @dossier NVARCHAR(400)=CONVERT(NVARCHAR(400),SERVERPROPERTY('InstanceDefaultBackupPath'));
DECLARE @f NVARCHAR(500)=@dossier+N'\DW_MoroccanTalent_avant_V2_'+FORMAT(SYSDATETIME(),'yyyyMMdd_HHmmss')+N'.bak';
BACKUP DATABASE DW_MoroccanTalent TO DISK=@f WITH COPY_ONLY, CHECKSUM, INIT, NAME=N'DW_MoroccanTalent avant migration V2';
RESTORE VERIFYONLY FROM DISK=@f WITH CHECKSUM;
SELECT @f AS fichier_sauvegarde;
GO
/* Retour arrière complet (à lancer manuellement, uniquement en cas de besoin) :
   USE master;
   ALTER DATABASE DW_MoroccanTalent SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
   RESTORE DATABASE DW_MoroccanTalent FROM DISK=N'<fichier_sauvegarde>' WITH REPLACE, CHECKSUM;
   ALTER DATABASE DW_MoroccanTalent SET MULTI_USER;
*/
