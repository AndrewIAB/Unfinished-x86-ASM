# Generate FAT file system with sysfiles folder

ACCEPTABLE_SECTORS_PER_CLUSTER = (1, 2, 4, 8, 16, 32, 64, 128)

class FAT12File:
    pass

# Will always have a single FAT table
# Default to FAT ID/Type of 0xF0
# Hidden sectors default to 0
# Default physical description:
#   Sectors per track = 36
#   Heads = 2
#   Tracks per size = 80 (unused?)
# To calculate:
#   Reserved sectors
#   Total logical sectors
class FAT16Disk:
    def __init__(self, sectorSize, sectorsPerCluster, maxRootEntries, sectorsPerFat, shortJumpDist = 0x3C):
        assert(sectorsPerCluster in ACCEPTABLE_SECTORS_PER_CLUSTER)
        assert(sectorSize > 0)

        # Init defaults
        
        self.sectorsPerTrack = 36
        self.totalSides = 2
        # Usually will have 2 for redundancy, im lazayy
        self.fatTables = 1
        self.fatId = 0xF0
    
        # Should always reserve bootloader, also use additional reserved sectors to hold data external to filesystem
        # FATs start after reserved sectors
        self.reservedSectors = 1
        self.totalLogicalSectors = 0

        # Code to insert alongside Boot Record (must be <= 448 bytes)
        self.bootsectCode = b''
        # Data to be reserved (should be padded to fill sectors fully)
        self.reservedData = b''
        self.files = []

        # Init from params
        
        self.sectorSize = sectorSize
        self.sectorsPerCluster = sectorsPerCluster
        self.maxRootEntries = maxRootEntries
        self.sectorsPerFat = sectorsPerFat
        self.shortJumpDist = shortJumpDist

    def AddReservedData(self, data):
        assert((len(data) % 512) == 0)
        self.reservedData += data
        self.reservedSectors += len(data) // self.sectorSize

    # Returns BPB bytearray
    def GenBPB(self):
        data = b''
        # JMP SHORT {self.shortJumpDist}, NOP (3 BYTES)
        data += bytes((0xEB, self.shortJumpDist, 0x90))
        # OEM (8 BYTES)
        data += bytes("GENFAT16", "ascii")
        # Bytes per sector (WORD)
        data += self.sectorSize.to_bytes(2, 'little')
        # Sectors per cluster (BYTE)
        data += self.sectorsPerCluster.to_bytes(1)
        # Reserved sectors (WORD)
        data += self.reservedSectors.to_bytes(2, 'little')
        # FAT tables (WORD)
        data += self.fatTables.to_bytes(1)
        # Root entries (WORD)
        data += self.maxRootEntries.to_bytes(2, 'little')
        # Total sectors (WORD)
        data += self.totalLogicalSectors.to_bytes(2, 'little')
        # FAT ID/Type (BYTE)
        data += self.fatId.to_bytes(1)
        # Sectors per FAT (WORD)
        data += self.sectorsPerFat.to_bytes(2, 'little')
        # Sectors per track (WORD)
        data += self.sectorsPerTrack.to_bytes(2, 'little')
        # Number of sides (WORD)
        data += self.totalSides.to_bytes(2, 'little')
        # Number of hidden sectors (DWORD) (NOT USING)
        data += (0).to_bytes(4)
        # Large sector count (DWORD) (NOT USING)
        data += (0).to_bytes(4)

        # Extended Boot Record for FAT12/FAT16

        # Drive number (BYTE) (DEFAULT TO FLOPPY DISK 1, SO 0x0)
        data += (0).to_bytes(1)
        # Windows NT flags (BYTE) (RESERVED/NOT USING)
        data += (0).to_bytes(1)
        # Signiture (BYTE)
        data += (0x28).to_bytes(1)
        # Volume "Serial number" (DWORD) (NOT USING)
        data += (0).to_bytes(4)
        # Volume Label (11 BYTES) (NOT USING, PAD WITH SPACES)
        data += bytes(" " * 11, "ascii")
        # System identifier string (8 BYTES) (NOT USING, PAD WITH SPACES)
        data += bytes(" " * 8, "ascii")

        assert(len(self.bootsectCode) == 448)

        # Bootsector code
        data += self.bootsectCode

        # Bootsector signiture (WORD)
        data += (0xAA55).to_bytes(2, 'little')

        return data

    def GetBinary(self):
        bootRecord = self.GenBPB()

        return bootRecord + self.reservedData

SECTOR_SIZE = 512
SECTORS_PER_CLUSTER = 2
ROOT_ENTRIES = 8
FAT_SECTORS = 4

bootsectCode = b''
with open("bin\\bootsect.bin", 'rb') as f:
    bootsectCode = f.read()

bootloaderCode = b''
with open("bin\\bootloader.bin", 'rb') as f:
    bootloaderCode = f.read()

fatDisk = FAT16Disk(SECTOR_SIZE, SECTORS_PER_CLUSTER, ROOT_ENTRIES, FAT_SECTORS)

fatDisk.bootsectCode = bootsectCode
fatDisk.AddReservedData(bootloaderCode)

with open("main.bin", 'wb') as f:
    f.write(fatDisk.GetBinary())
