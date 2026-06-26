# Generate custom file system with file structure of sysfiles folder

BOOTSECT_CODE_SIZE = 454
# Jump past filesystem header
BOOTSECT_JUMP_DIST = 0x38
# Mostly standardized
SECTOR_SIZE = 512
# 8 sectors, or 4 KiB, or 1 page
BLOCK_SIZE = 4096
BLOCK_SECTORS = 8
MAX_NAME_LEN = 32
MAX_DESCRIPTION_LEN = 1024
FILE_ICON_SIZE = 1024
# 4 Bytes per entry
MAX_DIRECTORY_FILES = 4052 // 4
# sizeof block - sizeof block ptr
MAX_BLOCK_DATA = BLOCK_SIZE - 4

# The system prefix just means the structure can't be deleted
HEADER_TYPE_NONE = 0x00
HEADER_TYPE_DIRECTORY = 0x01
HEADER_TYPE_SYSTEM_DIRECTORY = 0x11
HEADER_TYPE_FILE = 0x02
HEADER_TYPE_SYSTEM_FILE = 0x12

def UniformHex(val : int, digits : int):
    hstr = hex(val)[2:]
    return '0' * (digits - len(hstr)) + hstr

# Return byte array
def AssembleBaseFileHeader(name, objectCount : int, headerType : int):
    assert(len(name) < MAX_NAME_LEN)
        
    headerData = bytearray()
    # To be replaced when assembling disk system
    # Next block ptr (DWORD)
    headerData += bytes((0, 0, 0, 0))
    # Name
    headerData += name.encode('ascii')
    # Null terminator / zero-padding (32 BYTES)
    headerData += (0).to_bytes(MAX_NAME_LEN - len(name))
    # Number of files / blocks (WORD)
    headerData += objectCount.to_bytes(2, 'little')
    # Padding (2 BYTES)
    headerData += bytes((0, 0))
    # Header type (BYTE)
    headerData += headerType.to_bytes(1)
    # Padding (3 BYTES)
    headerData += bytes((0, 0, 0))

    return headerData

class DiskFile:
    def __init__(self, name : str, description : str, iconBitmap : bytearray, isSystem: bool):
        assert(len(name) < MAX_NAME_LEN)
        assert(len(description) < MAX_DESCRIPTION_LEN)
        assert(len(iconBitmap) == 0 or len(iconBitmap) == FILE_ICON_SIZE)
        
        self.name = name
        self.description = description
        self.iconBitmap = iconBitmap if len(iconBitmap) != 0 else (0).to_bytes(FILE_ICON_SIZE)
        self.isSystem = isSystem
        self.objectCount = 1
        self.data = bytearray()

    # Add data in the form of byte array
    def AddData(self, data : bytearray):
        self.data += data
        self.objectCount = self.GetDataBlocks()
        #self.objectCount = len(self.data) // BLOCK_SIZE + 1
        #if (len(self.data) % BLOCK_SIZE == 0):
        #    self.objectCount += 1

    def GetDataBlocks(self):
        blockCount = 1
        size = len(self.data)
        # Each block has 4 bytes reserved at the beginning
        blockDataSize = BLOCK_SIZE - 4
        blockCount += size // blockDataSize
        if size % blockDataSize != 0:
            blockCount += 1
        
        return blockCount

    # Return list of bytearrays each with length of 4096 aswell as block ptrs to replace
    def AssembleBlocks(self):
        print("Assembling (F): " + self.name)
        
        blocks = []
        blockPtrs = []

        assert(len(self.description) < MAX_DESCRIPTION_LEN)

        # TODO
        data_checksum = [0] * 32

        headerType = HEADER_TYPE_SYSTEM_FILE if self.isSystem is True else HEADER_TYPE_FILE
        headerData = AssembleBaseFileHeader(self.name, self.objectCount, headerType)
        # Checksum (32 BYTES / 256 BITS)
        headerData += bytes(data_checksum)
        # Description (1024 BYTES)
        headerData += self.description.encode('ascii')
        # NULL terminator / zero padding
        headerData += (0).to_bytes(MAX_DESCRIPTION_LEN - len(self.description))
        # Image (1024 BYTES)
        headerData += self.iconBitmap
        # Zero padding
        headerData += (0).to_bytes(BLOCK_SIZE - len(headerData))

        assert(len(headerData) == BLOCK_SIZE)
        blocks.append(headerData)
        
        dataOff = 0
        while dataOff < len(self.data):
            # Replace first 4 bytes with real offset later
            blocks.append(bytes((0, 0, 0, 0)) + self.data[dataOff : min(dataOff + MAX_BLOCK_DATA, len(self.data))])
            blocks[-1] += (0).to_bytes(BLOCK_SIZE - len(blocks[-1]))
            assert(len(blocks[-1]) == BLOCK_SIZE)
            dataOff += MAX_BLOCK_DATA

        # Don't modify last block / leave ptr as zero
        # Null ptr means end of chain
        for idx in range(len(blocks) - 1):
            blockPtrs.append((idx * BLOCK_SIZE, idx + 1))
        # Terminating block
        # Don't actually need to add to list, since this should stay zero
        #blockPtrs.append(((len(blocks) - 1) * BLOCK_SIZE, 0))

        return blocks, blockPtrs

class DiskDirectory:
    def __init__(self, name, isSystem):
        assert(len(name) < 32)
        
        self.name = name
        self.isSystem = isSystem
        self.objectCount = 0
        self.files = []

    def AddFile(self, file : DiskFile or DiskDirectory):
        self.objectCount += 1
        self.files.append(file)

    # Return list of bytearrays each with length of 4096 aswell as indices to block ptrs with their appropriate offsets
    def AssembleBlocks(self):
        print("Assembling (D): " + self.name)
        
        blocks = []
        blockPtrs = []

        assert(len(self.name) < 32)

        headerType = HEADER_TYPE_SYSTEM_DIRECTORY if self.isSystem is True else HEADER_TYPE_DIRECTORY
        headerData = AssembleBaseFileHeader(self.name, self.objectCount, headerType)

        fileOffset = 1
        for idx in range(self.objectCount):
            blockPtrs.append((len(headerData), fileOffset))
            fileOffset += self.files[idx].objectCount
            headerData += bytes((0, 0, 0, 0))
    
        # Pad remaining data to block boundary
        headerData += (0).to_bytes(BLOCK_SIZE - len(headerData))

        assert(len(headerData) == BLOCK_SIZE)
        blocks.append(headerData)

        blockOffset = 1

        for f in self.files:
            print(f.name + " --> " + self.name)
            
            fileBlocks, fileBlockPtrs = f.AssembleBlocks()

            for ptr in fileBlockPtrs:
                blockPtrs.append((ptr[0] + blockOffset * BLOCK_SIZE, ptr[1] + blockOffset))
                print(UniformHex(ptr[0], 8), ptr[1], end='\t')
                print("-->", end='\t')
                print(UniformHex(blockPtrs[-1][0], 8), blockPtrs[-1][1])

            blockOffset += f.objectCount

            blocks += fileBlocks

        return blocks, blockPtrs

class DiskGenerator:
    def __init__(self, bootsectCode):
        # Init defaults
        
        self.reservedSectors = 1
        self.additionalSectors = 0
        
        # Code to insert alongside Boot Record (must be == 436 bytes)
        self.bootsectCode = bootsectCode
        # Data to be reserved (should be padded to fill sectors fully)
        self.reservedData = bytearray()

    def AddReservedData(self, data):
        #assert((len(data) % 512) == 0)
        self.reservedData += data
        if len(data) % 512 != 0:
            self.reservedData += bytes((0,) * (512 - len(data)))
        numSectors = len(data) // 512

        self.reservedSectors += numSectors

    def AddBlankSectors(self, count):
        self.additionalSectors += 1

    def AddBlankBlocks(self, count):
        self.additionalSectors += BLOCK_SECTORS

    # Returns BPB bytearray
    def GenBPB(self, totalLogicalSectors, totalUsedLogicalSectors):
        data = bytearray()

        self.reservedSectors += BLOCK_SECTORS - self.reservedSectors % BLOCK_SECTORS
        self.reservedData += bytes((0xCE,) * (self.reservedSectors * SECTOR_SIZE - len(self.reservedData)))
        print(self.reservedSectors * BLOCK_SIZE, len(self.reservedData))
        assert(self.reservedSectors < 128)
        
        # JMP SHORT, NOP, NOP (4 BYTES)
        data += bytes((0xEB, BOOTSECT_JUMP_DIST - 2, 0x90, 0))
        # Reserved sectors (BYTE)
        data += self.reservedSectors.to_bytes(1, 'little')
        # Padding
        data += bytes((0, 0, 0))
        # Total sector count (QWORD)
        data += (totalLogicalSectors).to_bytes(8, 'little')
        # Used sector count (QWORD)
        data += (totalUsedLogicalSectors).to_bytes(8, 'little')
        # Total storage on disk (QWORD)
        data += (totalLogicalSectors * 512).to_bytes(8, 'little')

        # Pad to bootsector code
        data += (0).to_bytes(BOOTSECT_JUMP_DIST - len(data))

        assert(len(self.bootsectCode) == BOOTSECT_CODE_SIZE)

        # Bootsector code
        data += self.bootsectCode

        # Bootsector signiture (WORD)
        data += (0xAA55).to_bytes(2, 'little')

        return data

    def GetBinary(self, rootDirectory):
        data = bytearray()

        # Adding BPB to beginning after rest of data in order to gauge the size of the disk
        data += bytes((0,) * SECTOR_SIZE)

        # Add reserved data
        data += self.reservedData

        # Align to next block boundary
        data += bytearray((0,) * (BLOCK_SIZE - len(data) % BLOCK_SIZE))

        # Available memory table / free data ranges
        freeDataRangeOffset = len(data)
        data += bytearray((0,) * (BLOCK_SIZE))

        print("Free data range block:", freeDataRangeOffset // BLOCK_SIZE, "Rem", freeDataRangeOffset % BLOCK_SIZE)

        # Add directories / files

        rootBlocks, rootBlockPtrs = rootDirectory.AssembleBlocks()
        rootBlockOffset = len(data) // BLOCK_SIZE

        for block in rootBlocks:
            assert(len(block) == BLOCK_SIZE)
            data += block

        print("Replacing pointer offsets")

        # Replace ptr data and add blocks
        for ptr in rootBlockPtrs:
            offPtr = (ptr[0] + rootBlockOffset * BLOCK_SIZE, ptr[1] + rootBlockOffset)
            print(UniformHex(offPtr[0], 16), offPtr[1])
            data[offPtr[0] : offPtr[0] + 4] = offPtr[1].to_bytes(4, 'little')

        # Update free memory range
        if (self.additionalSectors // BLOCK_SECTORS) > 0:
            # Next block after last used block
            minRange = len(data) // BLOCK_SIZE + 1
            # Add new data to end
            data += bytes((0,) * 512 * self.additionalSectors)
            # Last available block
            maxRange = len(data) // BLOCK_SIZE
            # Place in free data range
            data[freeDataRangeOffset + 0 : freeDataRangeOffset + 4] = minRange.to_bytes(4, 'little')
            data[freeDataRangeOffset + 4 : freeDataRangeOffset + 8] = maxRange.to_bytes(4, 'little')

        totalSectors = len(data) // SECTOR_SIZE
        totalUsedSectors = totalSectors - self.additionalSectors

        data[0 : SECTOR_SIZE] = self.GenBPB(totalSectors, totalUsedSectors)

        print("Rem", len(data) % BLOCK_SIZE)
            
        print("Total logical blocks:", totalSectors // BLOCK_SECTORS)
        print("Total used blocks:", totalUsedSectors // BLOCK_SECTORS)

        # Print visualization
        if input("Print ROM? (Y to print) ").upper() == 'Y':
            printText = []

            for idx, n in enumerate(data):
                hstr = hex(idx)[2:]
                sectstr = hex(idx // SECTOR_SIZE)[2:]
                blockstr = hex(idx // BLOCK_SIZE)[2:]

                ABS_ADDR_LEN = 16
                SECTOR_ADDR_LEN = 8
                BLOCK_ADDR_LEN = 8
                
                if idx % SECTOR_SIZE == 0:
                    printText.append('=' * ABS_ADDR_LEN + '\t' + '=' * (16 * 3) + ' ' + '0' * (SECTOR_ADDR_LEN -len(sectstr)) + sectstr)

                    if idx % BLOCK_SIZE == 0:
                        printText.append(' ' + '0' * (BLOCK_ADDR_LEN - len(blockstr)) + blockstr)

                    printText.append('\n')


                if idx % 16 == 0:
                    printText.append('0' * (ABS_ADDR_LEN - len(hstr)) + hstr + '\t')
                
                hstr = hex(n)[2:]
                printText.append('0' * (2 -len(hstr)) + hstr + ' ')
                if idx % 16 == 15:
                    printText.append('\n')

            print(''.join(printText))

        assert(len(data) % BLOCK_SIZE == 0)

        return data

SECTOR_SIZE = 512
SECTORS_PER_CLUSTER = 2
ROOT_ENTRIES = 8
FAT_SECTORS = 4

bootsectCode = bytearray()
with open("bin\\bootsect.bin", 'rb') as f:
    bootsectCode = f.read()

bootloaderCode = bytearray()
with open("bin\\bootloader.bin", 'rb') as f:
    bootloaderCode = f.read()

fatDisk = DiskGenerator(bootsectCode)

fatDisk.bootsectCode = bootsectCode
fatDisk.AddReservedData(bootloaderCode)

fatDisk.AddBlankBlocks(32)

rootDirectory = DiskDirectory("root", True)
aDirectory = DiskDirectory("a", False)
rootDirectory.AddFile(aDirectory)

file = DiskFile("Test.txt", "", bytearray([]), True)
with open("Test.txt") as f:
    file.AddData(f.read().encode('ascii'))
aDirectory.AddFile(file)

with open("main.bin", 'wb') as f:
    f.write(fatDisk.GetBinary(rootDirectory))
